//go:build integration

// Package testdb gives integration tests a fresh, migrated and seeded Postgres database.
//
//	TEST_DATABASE_URL=postgres://alanfelez:alanfelez@localhost:15432/postgres?sslmode=disable \
//	  go test -tags integration ./...          (or: task test:integration)
//
// Each call creates a throwaway database (a copy of a migrated template; the role needs CREATEDB) and drops it when the test ends.
// Without TEST_DATABASE_URL the test is skipped.
package testdb

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"database/sql"
	"encoding/hex"
	"fmt"
	"io"
	"io/fs"
	"log/slog"
	"net/url"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib" // database/sql driver for goose
	"github.com/pressly/goose/v3"

	"github.com/alanfelez/alanfelez/services/api/internal/seed"
	"github.com/alanfelez/alanfelez/services/api/migrations"
)

// New returns a pool on a new database with every migration and the "reference" seed profile applied.
//
// Running all migrations (several MB of SQL) and the seed for every test took longer than the 10 minute test limit once
// the price history was loaded, so they run once into a template database; each test then gets a copy of it
// (CREATE DATABASE … TEMPLATE, a file copy). The template is named after a hash of the migrations and seed files, so it
// is reused by later runs and rebuilt when either changes (old templates, named it_tpl_…, can be dropped by hand).
func New(t *testing.T) *pgxpool.Pool {
	t.Helper()
	base := os.Getenv("TEST_DATABASE_URL")
	if base == "" {
		t.Skip("TEST_DATABASE_URL not set")
	}
	ctx := context.Background()
	name := "it_" + randomHex(6)

	tpl, err := ensureTemplate(ctx, base)
	if err != nil {
		t.Fatalf("testdb: template: %v", err)
	}
	admin, err := pgx.Connect(ctx, base)
	if err != nil {
		t.Fatalf("testdb: connect: %v", err)
	}
	if _, err := admin.Exec(ctx, "CREATE DATABASE "+name+" TEMPLATE "+tpl); err != nil {
		t.Fatalf("testdb: create database: %v", err)
	}
	_ = admin.Close(ctx)

	pool, err := pgxpool.New(ctx, withDatabase(t, base, name))
	if err != nil {
		t.Fatalf("testdb: pool: %v", err)
	}
	t.Cleanup(func() {
		pool.Close()
		c, err := pgx.Connect(context.Background(), base)
		if err != nil {
			return
		}
		defer func() { _ = c.Close(context.Background()) }()
		_, _ = c.Exec(context.Background(), "DROP DATABASE IF EXISTS "+name+" WITH (FORCE)")
	})
	return pool
}

// templateLock is the Postgres advisory lock that keeps parallel test processes from building the template twice.
const templateLock = 7_461_903

// ensureTemplate returns the name of the migrated and seeded template database, building it if it does not exist yet.
func ensureTemplate(ctx context.Context, base string) (string, error) {
	hash, err := inputsHash()
	if err != nil {
		return "", err
	}
	tpl := "it_tpl_" + hash
	admin, err := pgx.Connect(ctx, base)
	if err != nil {
		return "", fmt.Errorf("connect: %w", err)
	}
	defer func() { _ = admin.Close(ctx) }()
	if _, err := admin.Exec(ctx, "SELECT pg_advisory_lock($1)", templateLock); err != nil {
		return "", fmt.Errorf("lock: %w", err)
	}
	defer func() { _, _ = admin.Exec(ctx, "SELECT pg_advisory_unlock($1)", templateLock) }()

	var exists bool
	if err := admin.QueryRow(ctx, "SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname = $1)", tpl).Scan(&exists); err != nil {
		return "", fmt.Errorf("look up: %w", err)
	}
	if exists {
		return tpl, nil
	}
	// Built under another name and renamed at the end, so a crash never leaves a half-built template behind.
	build := tpl + "_build"
	_, _ = admin.Exec(ctx, "DROP DATABASE IF EXISTS "+build+" WITH (FORCE)")
	if _, err := admin.Exec(ctx, "CREATE DATABASE "+build); err != nil {
		return "", fmt.Errorf("create: %w", err)
	}
	dsn, err := dsnFor(base, build)
	if err != nil {
		return "", err
	}
	sqlDB, err := sql.Open("pgx", dsn)
	if err != nil {
		return "", fmt.Errorf("open: %w", err)
	}
	p, err := goose.NewProvider(goose.DialectPostgres, sqlDB, migrations.FS)
	if err != nil {
		return "", fmt.Errorf("goose: %w", err)
	}
	if _, err := p.Up(ctx); err != nil {
		return "", fmt.Errorf("migrate: %w", err)
	}
	_ = sqlDB.Close()
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		return "", fmt.Errorf("pool: %w", err)
	}
	quiet := slog.New(slog.NewTextHandler(io.Discard, nil))
	err = seed.Apply(ctx, pool, seed.Options{Dir: seedDir(), Profiles: []string{"reference"}}, quiet)
	pool.Close()
	if err != nil {
		return "", fmt.Errorf("seed: %w", err)
	}
	if _, err := admin.Exec(ctx, "ALTER DATABASE "+build+" RENAME TO "+tpl); err != nil {
		return "", fmt.Errorf("rename: %w", err)
	}
	return tpl, nil
}

// inputsHash identifies the migrations and seed files a template was built from.
func inputsHash() (string, error) {
	h := sha256.New()
	add := func(fsys fs.FS, root string) error {
		return fs.WalkDir(fsys, root, func(path string, d fs.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return err
			}
			b, err := fs.ReadFile(fsys, path)
			if err != nil {
				return fmt.Errorf("read %s: %w", path, err)
			}
			_, _ = h.Write([]byte(path))
			_, _ = h.Write(b)
			return nil
		})
	}
	if err := add(migrations.FS, "."); err != nil {
		return "", fmt.Errorf("hash migrations: %w", err)
	}
	if err := add(os.DirFS(seedDir()), "."); err != nil {
		return "", fmt.Errorf("hash seed: %w", err)
	}
	return hex.EncodeToString(h.Sum(nil))[:12], nil
}

// dsnFor is base with another database name.
func dsnFor(base, database string) (string, error) {
	u, err := url.Parse(base)
	if err != nil {
		return "", fmt.Errorf("parse url: %w", err)
	}
	u.Path = "/" + database
	return u.String(), nil
}

func withDatabase(t *testing.T, base, database string) string {
	t.Helper()
	dsn, err := dsnFor(base, database)
	if err != nil {
		t.Fatalf("testdb: %v", err)
	}
	return dsn
}

// seedDir is config/seed at the repository root, found relative to this file.
func seedDir() string {
	_, file, _, _ := runtime.Caller(0)
	return filepath.Join(filepath.Dir(file), "..", "..", "..", "..", "config", "seed")
}

func randomHex(n int) string {
	b := make([]byte, n)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}

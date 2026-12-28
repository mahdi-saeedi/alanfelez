// Command alanfelez is the single backend binary. One image, several roles:
//
//	alanfelez serve       HTTP API (+ live price stream)
//	alanfelez worker      background jobs (River): price fetching, clean-up
//	alanfelez migrate     apply database migrations (goose, embedded) and River's schema
//	alanfelez seed        load initial data from config/seed (idempotent)
//	alanfelez bootstrap   migrate + seed; run once per deploy (compose job / Argo CD PreSync hook)
//	alanfelez healthcheck exit 0 if the local server is ready (container HEALTHCHECK; image has no curl)
//	alanfelez version     print build information
//
// Kubernetes runs the same image with different args, so the schema, seed loader and
// API that ship together are always the versions that were tested together.
package main

import (
	"context"
	"database/sql"
	"errors"
	"flag"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib" // database/sql driver for goose
	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/lock"
	"github.com/redis/go-redis/v9"
	"github.com/riverqueue/river/riverdriver/riverpgxv5"
	"github.com/riverqueue/river/rivermigrate"

	"github.com/alanfelez/alanfelez/services/api/internal/api"
	"github.com/alanfelez/alanfelez/services/api/internal/auth"
	"github.com/alanfelez/alanfelez/services/api/internal/billing"
	"github.com/alanfelez/alanfelez/services/api/internal/identity"
	"github.com/alanfelez/alanfelez/services/api/internal/jobs"
	"github.com/alanfelez/alanfelez/services/api/internal/mcpproxy"
	"github.com/alanfelez/alanfelez/services/api/internal/notify"
	"github.com/alanfelez/alanfelez/services/api/internal/payment"
	"github.com/alanfelez/alanfelez/services/api/internal/payment/mock"
	"github.com/alanfelez/alanfelez/services/api/internal/payment/zibal"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/config"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/db"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/httpx"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/logx"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/ratelimit"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/respcache"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/live"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source/brsapi"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source/demo"
	"github.com/alanfelez/alanfelez/services/api/internal/seed"
	"github.com/alanfelez/alanfelez/services/api/internal/storage"
	"github.com/alanfelez/alanfelez/services/api/migrations"
)

// Set at build time: -ldflags "-X main.version=… -X main.commit=…"
var (
	version = "dev"
	commit  = "none"
)

const usage = `usage: alanfelez <serve|worker|migrate|seed|bootstrap|healthcheck|version> [flags]`

func main() {
	if len(os.Args) < 2 {
		fmt.Fprintln(os.Stderr, usage)
		os.Exit(2)
	}
	cmd, args := os.Args[1], os.Args[2:]
	switch cmd {
	case "version":
		fmt.Printf("alanfelez %s (%s)\n", version, commit)
		return
	case "healthcheck":
		os.Exit(healthcheck())
	}

	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	log := logx.New(os.Stdout, cfg.LogLevel, cfg.LogFormat).With("app", "alanfelez", "cmd", cmd, "version", version, "env", cfg.Env)
	slog.SetDefault(log)

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	switch cmd {
	case "serve":
		err = serve(ctx, cfg, log)
	case "worker":
		err = worker(ctx, cfg, log)
	case "migrate":
		err = migrate(ctx, cfg, log)
	case "seed":
		fs := flag.NewFlagSet("seed", flag.ExitOnError)
		force := fs.Bool("force", false, "re-apply seed files even if unchanged")
		_ = fs.Parse(args)
		err = runSeed(ctx, cfg, log, *force)
	case "bootstrap":
		if err = migrate(ctx, cfg, log); err == nil {
			err = runSeed(ctx, cfg, log, false)
		}
	default:
		fmt.Fprintln(os.Stderr, usage)
		os.Exit(2)
	}
	if err != nil {
		log.Error("command failed", "err", err)
		os.Exit(1)
	}
}

func serve(ctx context.Context, cfg config.Config, log *slog.Logger) error {
	startCtx, cancel := context.WithTimeout(ctx, cfg.StartupTimeout)
	defer cancel()

	pool, err := db.Connect(startCtx, cfg.DatabaseURL, log)
	if err != nil {
		return err
	}
	defer pool.Close()
	rdb, err := connectRedis(cfg)
	if err != nil {
		return err
	}
	defer func() { _ = rdb.Close() }()

	trusted, err := httpx.ParsePrefixes(cfg.TrustedProxies)
	if err != nil {
		return fmt.Errorf("TRUSTED_PROXIES: %w", err)
	}
	router := httpx.NewRouter(log, cfg.CORSOrigins, map[string]httpx.Pinger{
		"postgres": pool,
		"redis":    redisPinger{rdb},
	}, httpx.ClientInfo(trusted))
	verifier := auth.NewOIDCVerifier(ctx, cfg.OIDC.IssuerURL, cfg.OIDC.JWKSURL, cfg.OIDC.Audience)
	gw, mockGW, err := newGateway(cfg, rdb, pool)
	if err != nil {
		return err
	}
	bill := billing.NewService(billing.Config{Pool: pool, Gateway: gw, CallbackURL: cfg.PaymentCallbackURL(), Log: log})
	opts := []api.Option{api.WithLimiter(ratelimit.NewRedis(rdb)), api.WithLogger(log), api.WithGateway(gw.Name())}
	if cfg.SMSProvider == "smsir" && cfg.SmsIr.APIKey != "" {
		opts = append(opts, api.WithSmsCredit(notify.SmsIr{HTTP: &http.Client{Timeout: 15 * time.Second}, BaseURL: cfg.SmsIr.BaseURL, APIKey: cfg.SmsIr.APIKey}.Credit))
	}
	kc := cfg.KeycloakAdmin
	if k := identity.NewKeycloak(kc.URL, kc.Realm, kc.ClientID, kc.ClientSecret); k != nil {
		opts = append(opts, api.WithIdentity(k), api.WithStaffDirectory(k))
	} else {
		log.Info("user deletion is off: no KEYCLOAK_ADMIN_CLIENT_SECRET")
	}
	store, err := storage.New(cfg.Storage)
	if err != nil {
		return err
	}
	if store != nil {
		opts = append(opts, api.WithStorage(store))
	} else {
		log.Info("video upload is off: no object storage (STORAGE_*)")
	}
	opts = append(opts, api.WithCache(respcache.New(rdb))) // price lists and charts from Redis (ARCHITECTURE §4.6)
	server := api.NewServer(pool, prices.NewService(pool, live.NewPublisher(rdb), log), bill, opts...)
	if mockGW != nil {
		mockGW.Routes(router) // the fake gateway page (never in production: config refuses it)
		log.Warn("payments use the MOCK gateway (no real money)", "page", cfg.PublicURL+mock.PathPrefix)
	}

	// Live prices: one Redis subscription per process, fanned out to SSE clients. streams is cancelled on
	// shutdown so open streams end (browsers reconnect to another pod) instead of holding the drain.
	streams, stopStreams := context.WithCancel(context.WithoutCancel(ctx))
	defer stopStreams()
	hub := live.NewHub(rdb, log)
	go hub.Run(streams)
	api.Mount(router, server, verifier, hub, log, trusted)
	if cfg.MCPUpstream != "" {
		// ArvanCloud's MCP server for a claude.ai connector: the caller's own key, renamed (ADR-0031).
		mcp, err := mcpproxy.New(cfg.MCPUpstream)
		if err != nil {
			return fmt.Errorf("MCP_UPSTREAM: %w", err)
		}
		router.Handle(mcpproxy.Prefix, mcp)
		router.Handle(mcpproxy.Prefix+"/*", mcp)
	}

	srv := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           router,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		IdleTimeout:       120 * time.Second,
		// No WriteTimeout: SSE streams are long-lived; per-route timeouts apply instead.
	}
	srv.RegisterOnShutdown(stopStreams)
	return listen(ctx, srv, cfg, log)
}

// worker runs background jobs. It also serves /healthz and /readyz on HTTP_ADDR for probes.
func worker(ctx context.Context, cfg config.Config, log *slog.Logger) error {
	startCtx, cancel := context.WithTimeout(ctx, cfg.StartupTimeout)
	defer cancel()

	pool, err := db.Connect(startCtx, cfg.DatabaseURL, log)
	if err != nil {
		return err
	}
	defer pool.Close()
	rdb, err := connectRedis(cfg)
	if err != nil {
		return err
	}
	defer func() { _ = rdb.Close() }()

	reg := source.NewRegistry()
	if cfg.Prices.DemoAllowed {
		reg.Register(demo.Provider, demo.New)
	}
	reg.Register(brsapi.Provider, brsapi.Factory(brsapi.BaseURL, jobs.StoredWorldPriceKey(pool)))
	gw, _, err := newGateway(cfg, rdb, pool)
	if err != nil {
		return err
	}
	var sms notify.SMS
	switch cfg.SMSProvider {
	case "console":
		sms = notify.Console{Log: log}
	case "smsir":
		tmpl, err := notify.ParseTemplates(cfg.SmsIr.Templates)
		if err != nil {
			return err //nolint:wrapcheck // names the setting already
		}
		if cfg.SmsIr.APIKey == "" || len(tmpl) == 0 {
			log.Warn("SMS_PROVIDER=smsir without SMSIR_API_KEY or SMSIR_TEMPLATES: messages will fail and be logged as failed")
		}
		sms = notify.SmsIr{HTTP: &http.Client{Timeout: 20 * time.Second}, BaseURL: cfg.SmsIr.BaseURL, APIKey: cfg.SmsIr.APIKey, Templates: tmpl}
	case "none":
		log.Warn("SMS_PROVIDER=none: renewal reminders are off")
	default:
		return fmt.Errorf("unknown SMS_PROVIDER %q", cfg.SMSProvider)
	}
	client, err := jobs.NewClient(startCtx, jobs.Config{
		Pool: pool, Prices: prices.NewService(pool, live.NewPublisher(rdb), log), Registry: reg, Log: log,
		Billing:  billing.NewService(billing.Config{Pool: pool, Gateway: gw, CallbackURL: cfg.PaymentCallbackURL(), Log: log}),
		SMS:      sms,
		PlansURL: strings.TrimSuffix(cfg.WebURL, "/") + "/plans",
		WebURL:   cfg.WebURL,
		USDRate:  jobs.USDRateConfig{APIKey: cfg.ArzDigital.APIKey, BaseURL: cfg.ArzDigital.BaseURL, Slug: cfg.ArzDigital.Slug},
		RiverLog: logx.New(os.Stdout, "warn", cfg.LogFormat).With("app", "alanfelez", "cmd", "worker", "component", "river"),
	})
	if err != nil {
		return err
	}
	if err := client.Start(ctx); err != nil {
		return fmt.Errorf("worker: start: %w", err)
	}
	log.Info("worker started", "providers", reg.Providers())

	health := &http.Server{
		Addr: cfg.HTTPAddr, ReadHeaderTimeout: 5 * time.Second,
		Handler: httpx.NewRouter(log, nil, map[string]httpx.Pinger{"postgres": pool, "redis": redisPinger{rdb}}),
	}
	err = listen(ctx, health, cfg, log)

	stopCtx, cancelStop := context.WithTimeout(context.Background(), cfg.ShutdownTimeout)
	defer cancelStop()
	if stopErr := client.Stop(stopCtx); stopErr != nil {
		return errors.Join(err, fmt.Errorf("worker: stop: %w", stopErr))
	}
	return err
}

// listen serves until ctx is cancelled, then drains within ShutdownTimeout.
func listen(ctx context.Context, srv *http.Server, cfg config.Config, log *slog.Logger) error {
	errCh := make(chan error, 1)
	go func() {
		log.Info("http server listening", "addr", srv.Addr)
		errCh <- srv.ListenAndServe()
	}()

	select {
	case err := <-errCh:
		if !errors.Is(err, http.ErrServerClosed) {
			return fmt.Errorf("http server: %w", err)
		}
		return nil
	case <-ctx.Done():
	}
	log.Info("shutting down", "timeout", cfg.ShutdownTimeout)
	shutdownCtx, cancelShutdown := context.WithTimeout(context.Background(), cfg.ShutdownTimeout)
	defer cancelShutdown()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		return fmt.Errorf("http server shutdown: %w", err)
	}
	return nil
}

// newGateway picks the payment gateway (PAYMENTS_GATEWAY). The mock is returned separately so serve can mount its page.
func newGateway(cfg config.Config, rdb *redis.Client, pool *pgxpool.Pool) (payment.Gateway, *mock.Gateway, error) {
	switch cfg.Payments.Gateway {
	case mock.Name:
		g := mock.New(rdb, strings.TrimSuffix(cfg.PublicURL, "/"))
		return g, g, nil
	case zibal.Name:
		return zibal.New(zibal.BaseURL, billing.StoredMerchant(pool)), nil, nil
	case "none":
		return payment.Disabled{}, nil, nil
	default:
		return nil, nil, fmt.Errorf("unknown PAYMENTS_GATEWAY %q", cfg.Payments.Gateway)
	}
}

func connectRedis(cfg config.Config) (*redis.Client, error) {
	ropts, err := redis.ParseURL(cfg.RedisURL)
	if err != nil {
		return nil, fmt.Errorf("redis: parse url: %w", err)
	}
	return redis.NewClient(ropts), nil
}

// healthcheck probes /readyz on the local server (address from HTTP_ADDR).
func healthcheck() int {
	addr := os.Getenv("HTTP_ADDR")
	if addr == "" {
		addr = ":8080"
	}
	if addr[0] == ':' {
		addr = "127.0.0.1" + addr
	}
	c := http.Client{Timeout: 3 * time.Second}
	resp, err := c.Get("http://" + addr + "/readyz") //nolint:gosec,noctx // loopback probe; address comes from our own HTTP_ADDR
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		return 1
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode != http.StatusOK {
		fmt.Fprintln(os.Stderr, "not ready:", resp.Status)
		return 1
	}
	return 0
}

type redisPinger struct{ c *redis.Client }

func (p redisPinger) Ping(ctx context.Context) error {
	if err := p.c.Ping(ctx).Err(); err != nil {
		return fmt.Errorf("redis ping: %w", err)
	}
	return nil
}

// migrate applies all pending migrations, then River's. Postgres locks make concurrent runs safe.
func migrate(ctx context.Context, cfg config.Config, log *slog.Logger) error {
	startCtx, cancel := context.WithTimeout(ctx, cfg.StartupTimeout)
	defer cancel()
	// Wait for the database with the same backoff as the server.
	pool, err := db.Connect(startCtx, cfg.DatabaseURL, log)
	if err != nil {
		return err
	}
	defer pool.Close()

	sqlDB, err := sql.Open("pgx", cfg.DatabaseURL)
	if err != nil {
		return fmt.Errorf("migrate: open: %w", err)
	}
	defer func() { _ = sqlDB.Close() }()

	locker, err := lock.NewPostgresSessionLocker()
	if err != nil {
		return fmt.Errorf("migrate: locker: %w", err)
	}
	provider, err := goose.NewProvider(goose.DialectPostgres, sqlDB, migrations.FS, goose.WithSessionLocker(locker))
	if err != nil {
		return fmt.Errorf("migrate: provider: %w", err)
	}
	results, err := provider.Up(ctx)
	if err != nil {
		return fmt.Errorf("migrate: up: %w", err)
	}
	for _, r := range results {
		log.Info("migration applied", "version", r.Source.Version, "file", r.Source.Path, "duration", r.Duration)
	}
	current, err := provider.GetDBVersion(ctx)
	if err != nil {
		return fmt.Errorf("migrate: version: %w", err)
	}
	log.Info("database schema up to date", "version", current, "applied_now", len(results))

	// River's own tables live in the "river" schema (created by migration 00002).
	rm, err := rivermigrate.New(riverpgxv5.New(pool), &rivermigrate.Config{Schema: jobs.Schema, Logger: log})
	if err != nil {
		return fmt.Errorf("migrate: river: %w", err)
	}
	res, err := rm.Migrate(ctx, rivermigrate.DirectionUp, nil)
	if err != nil {
		return fmt.Errorf("migrate: river up: %w", err)
	}
	log.Info("river schema up to date", "applied_now", len(res.Versions))
	return nil
}

func runSeed(ctx context.Context, cfg config.Config, log *slog.Logger, force bool) error {
	startCtx, cancel := context.WithTimeout(ctx, cfg.StartupTimeout)
	defer cancel()
	pool, err := db.Connect(startCtx, cfg.DatabaseURL, log)
	if err != nil {
		return err
	}
	defer pool.Close()
	return applySeed(ctx, pool, cfg, log, force)
}

func applySeed(ctx context.Context, pool *pgxpool.Pool, cfg config.Config, log *slog.Logger, force bool) error {
	log.Info("seeding", "dir", cfg.Seed.Dir, "profiles", cfg.Seed.Profiles, "force", force)
	return seed.Apply(ctx, pool, seed.Options{Dir: cfg.Seed.Dir, Profiles: cfg.Seed.Profiles, Force: force}, log)
}

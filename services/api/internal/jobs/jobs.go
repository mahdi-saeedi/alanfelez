// Package jobs holds the background jobs run by `alanfelez worker` on River (ADR-0008).
//
//	prices.fetch            every source's fetch_interval_s: fetch → ingest (outlier gate) → publish
//	source_runs.cleanup     daily: delete fetch history older than 90 days (DATA_MODEL §4)
//	orders.expire           every 5 min: pending orders past their deadline → expired
//	subscriptions.remind    hourly: SMS 7, 3 and 1 days before a plan ends and on the day (once each per subscription)
//	alerts.check            every minute: Gold price SMS (IME updated, market updated, ±10 % alerts)
//	users.greet             every minute: the welcome SMS (once per number) and the thank-you SMS after a purchase
//
// Periodic jobs are built from market.sources when the worker starts; restart the worker (a rollout)
// after adding or re-timing a source.
package jobs

import (
	"context"
	"fmt"
	"log/slog"
	"net/http"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"
	"github.com/riverqueue/river/riverdriver/riverpgxv5"
	"github.com/riverqueue/river/rivertype"

	"github.com/alanfelez/alanfelez/services/api/internal/alerts"
	"github.com/alanfelez/alanfelez/services/api/internal/billing"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/notify"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
	"github.com/alanfelez/alanfelez/services/api/internal/prices/source"
	"github.com/alanfelez/alanfelez/services/api/internal/visits"
)

// Schema is where River keeps its tables (created by migration 00002, filled by `alanfelez migrate`).
const Schema = "river"

// FetchArgs fetches one source.
type FetchArgs struct {
	Source string `json:"source"`
}

// Kind implements river.JobArgs.
func (FetchArgs) Kind() string { return "prices.fetch" }

// InsertOpts allows one attempt (the next tick is the retry) and never two fetches of a source queued at once.
func (FetchArgs) InsertOpts() river.InsertOpts {
	return river.InsertOpts{
		MaxAttempts: 1,
		UniqueOpts: river.UniqueOpts{ByArgs: true, ByState: []rivertype.JobState{
			rivertype.JobStateAvailable, rivertype.JobStatePending, rivertype.JobStateRunning, rivertype.JobStateScheduled,
		}},
	}
}

// FetchWorker runs FetchArgs.
type FetchWorker struct {
	river.WorkerDefaults[FetchArgs]
	Pool     *pgxpool.Pool
	Prices   *prices.Service
	Registry *source.Registry
	Log      *slog.Logger
}

// Timeout bounds one fetch, including a first-start back-fill.
func (w *FetchWorker) Timeout(*river.Job[FetchArgs]) time.Duration { return 2 * time.Minute }

// Work fetches, ingests and records the run in market.source_runs.
func (w *FetchWorker) Work(ctx context.Context, job *river.Job[FetchArgs]) error {
	q := dbq.New(w.Pool)
	src, err := q.GetSourceBySlug(ctx, job.Args.Source)
	if err != nil {
		return fmt.Errorf("fetch %s: load source: %w", job.Args.Source, err)
	}
	if !src.Active {
		return nil
	}
	started := time.Now()
	stored, quarantined, runErr := w.run(ctx, q, src)
	run := dbq.InsertSourceRunParams{
		SourceID: src.ID, StartedAt: pgtype.Timestamptz{Time: started, Valid: true}, Status: "ok",
		Points: int32(stored), Quarantined: int32(quarantined), //nolint:gosec // bounded by batch size
	}
	if runErr != nil {
		run.Status, run.Error = "error", pgtype.Text{String: truncate(runErr.Error(), 500), Valid: true}
	}
	if err := q.InsertSourceRun(ctx, run); err != nil {
		w.Log.ErrorContext(ctx, "record source run", "source", src.Slug, "err", err)
	}
	if runErr != nil {
		w.Log.WarnContext(ctx, "source fetch failed", "source", src.Slug, "err", runErr)
		return runErr
	}
	w.Log.DebugContext(ctx, "source fetched", "source", src.Slug, "stored", stored, "quarantined", quarantined,
		"duration_ms", time.Since(started).Milliseconds())
	return nil
}

func (w *FetchWorker) run(ctx context.Context, q *dbq.Queries, src dbq.GetSourceBySlugRow) (stored, quarantined int, err error) {
	f, err := w.Registry.New(src.Provider, src.Config, source.Deps{Latest: latestFunc(q)})
	if err != nil {
		return 0, 0, err
	}
	now := time.Now()
	origin := prices.Origin{SourceID: src.ID}

	if bf, ok := f.(source.Backfiller); ok {
		has, err := q.SourceHasPoints(ctx, src.ID)
		if err != nil {
			return 0, 0, fmt.Errorf("check history: %w", err)
		}
		if !has {
			history, err := bf.Backfill(ctx, now)
			if err != nil {
				return 0, 0, fmt.Errorf("backfill: %w", err)
			}
			res, err := w.Prices.Ingest(ctx, origin, history, prices.IngestOptions{})
			if err != nil {
				return 0, 0, fmt.Errorf("backfill ingest: %w", err)
			}
			s, qq := count(res)
			w.Log.InfoContext(ctx, "source back-filled", "source", src.Slug, "points", s, "quarantined", qq)
		}
	}

	quotes, err := f.Fetch(ctx, now)
	if err != nil {
		return 0, 0, err
	}
	res, err := w.Prices.Ingest(ctx, origin, quotes, prices.IngestOptions{Publish: true})
	if err != nil {
		return 0, 0, err
	}
	stored, quarantined = count(res)
	return stored, quarantined, nil
}

func count(res []prices.Result) (stored, quarantined int) {
	for _, r := range res {
		switch r.Outcome {
		case prices.Stored:
			stored++
		case prices.Quarantined:
			quarantined++
		}
	}
	return stored, quarantined
}

func latestFunc(q *dbq.Queries) func(context.Context) (map[string]int64, error) {
	return func(ctx context.Context) (map[string]int64, error) {
		rows, err := q.LatestPriceBySlug(ctx)
		if err != nil {
			return nil, fmt.Errorf("latest prices: %w", err)
		}
		out := make(map[string]int64, len(rows))
		for _, r := range rows {
			out[r.Slug] = r.PriceMinor
		}
		return out, nil
	}
}

// CleanupArgs deletes old fetch history, visit counts older than visits.Retention and the visit salts of past days.
type CleanupArgs struct{}

// Kind implements river.JobArgs.
func (CleanupArgs) Kind() string { return "source_runs.cleanup" }

// CleanupWorker runs CleanupArgs.
type CleanupWorker struct {
	river.WorkerDefaults[CleanupArgs]
	Pool *pgxpool.Pool
	Log  *slog.Logger
}

// sourceRunRetention matches DATA_MODEL §4.
const sourceRunRetention = 90 * 24 * time.Hour

// Work implements river.Worker.
func (w *CleanupWorker) Work(ctx context.Context, _ *river.Job[CleanupArgs]) error {
	n, err := dbq.New(w.Pool).DeleteOldSourceRuns(ctx, pgtype.Timestamptz{Time: time.Now().Add(-sourceRunRetention), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup source runs: %w", err)
	}
	w.Log.InfoContext(ctx, "old source runs deleted", "rows", n)
	q, today := dbq.New(w.Pool), visits.Day(time.Now())
	// The day totals stay (no personal data), so the dashboard can show any past day.
	if _, err := q.SaveVisitTotals(ctx, pgtype.Date{Time: today, Valid: true}); err != nil {
		return fmt.Errorf("save visit totals: %w", err)
	}
	nv, err := q.DeleteOldVisits(ctx, pgtype.Date{Time: today.Add(-visits.Retention), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup visits: %w", err)
	}
	// Yesterday's salt is kept for visits recorded around midnight; older ones go, so old ids can't be recomputed.
	ns, err := q.DeleteOldVisitSalts(ctx, pgtype.Date{Time: today.AddDate(0, 0, -1), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup visit salts: %w", err)
	}
	// The per-visitor reach rows of «تحلیل بازدید» go with the visits (90 days); the nameless daily totals stay.
	nr, err := q.DeleteOldReach(ctx, pgtype.Date{Time: today.Add(-visits.Retention), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup reach: %w", err)
	}
	w.Log.InfoContext(ctx, "old visits deleted", "rows", nv, "salts", ns, "reach", nr)
	// User activity (admin «رفتار کاربران»): page views 1 year, the daily summary 2 years.
	npv, err := q.DeleteOldPageViews(ctx, pgtype.Date{Time: today.Add(-visits.PageViewRetention), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup page views: %w", err)
	}
	na, err := q.DeleteOldActivity(ctx, pgtype.Date{Time: today.Add(-visits.ActivityRetention), Valid: true})
	if err != nil {
		return fmt.Errorf("cleanup activity: %w", err)
	}
	w.Log.InfoContext(ctx, "old user activity deleted", "page_views", npv, "daily", na)
	return nil
}

// ExpireOrdersArgs abandons stale pending orders.
type ExpireOrdersArgs struct{}

// Kind implements river.JobArgs.
func (ExpireOrdersArgs) Kind() string { return "orders.expire" }

// ExpireOrdersWorker runs ExpireOrdersArgs.
type ExpireOrdersWorker struct {
	river.WorkerDefaults[ExpireOrdersArgs]
	Billing *billing.Service
	Log     *slog.Logger
}

// Work implements river.Worker.
func (w *ExpireOrdersWorker) Work(ctx context.Context, _ *river.Job[ExpireOrdersArgs]) error {
	n, err := w.Billing.ExpirePending(ctx)
	if err != nil {
		return err
	}
	if n > 0 {
		w.Log.InfoContext(ctx, "pending orders expired", "orders", n)
	}
	return nil
}

// RemindArgs sends renewal reminders.
type RemindArgs struct{}

// Kind implements river.JobArgs.
func (RemindArgs) Kind() string { return "subscriptions.remind" }

// RemindWorker runs RemindArgs.
type RemindWorker struct {
	river.WorkerDefaults[RemindArgs]
	Billing  *billing.Service
	SMS      notify.SMS
	PlansURL string
	Log      *slog.Logger
}

// Work implements river.Worker.
func (w *RemindWorker) Work(ctx context.Context, _ *river.Job[RemindArgs]) error {
	if alerts.Quiet(time.Now()) { // night pause 22:00–08:00 Tehran: the hourly job sends what is due after it
		return nil
	}
	n, err := w.Billing.SendReminders(ctx, w.SMS, w.PlansURL)
	if err != nil {
		return err
	}
	if n > 0 {
		w.Log.InfoContext(ctx, "renewal reminders sent", "sms", n)
	}
	return nil
}

// AlertsArgs sends the automatic Gold price SMS (alerts.Service.Auto: "prices updated" and 10 % moves). The manual
// alerts users set themselves (alerts.Service.Check) are no longer checked (client, 2026-10-27: they confused).
type AlertsArgs struct{}

// Kind implements river.JobArgs.
func (AlertsArgs) Kind() string { return "alerts.check" }

// AlertsWorker runs AlertsArgs.
type AlertsWorker struct {
	river.WorkerDefaults[AlertsArgs]
	Alerts *alerts.Service
	Log    *slog.Logger
}

// Work implements river.Worker.
func (w *AlertsWorker) Work(ctx context.Context, _ *river.Job[AlertsArgs]) error {
	n, err := w.Alerts.Auto(ctx)
	if err != nil {
		return err //nolint:wrapcheck // alerts errors say where they come from
	}
	if n > 0 {
		w.Log.InfoContext(ctx, "price SMS sent", "sms", n)
	}
	return nil
}

// GreetArgs sends the welcome SMS (once per mobile number) and the thank-you SMS after a purchase
// (billing.SendGreetings, client 2026-11-04).
type GreetArgs struct{}

// Kind implements river.JobArgs.
func (GreetArgs) Kind() string { return "users.greet" }

// GreetWorker runs GreetArgs.
type GreetWorker struct {
	river.WorkerDefaults[GreetArgs]
	Billing *billing.Service
	SMS     notify.SMS
	Log     *slog.Logger
}

// Work implements river.Worker.
func (w *GreetWorker) Work(ctx context.Context, _ *river.Job[GreetArgs]) error {
	if alerts.Quiet(time.Now()) { // night pause 22:00–08:00 Tehran: no SMS at all; it goes out after 08:00
		return nil
	}
	n, err := w.Billing.SendGreetings(ctx, w.SMS)
	if err != nil {
		return err //nolint:wrapcheck // billing errors say where they come from
	}
	if n > 0 {
		w.Log.InfoContext(ctx, "greeting SMS sent", "sms", n)
	}
	return nil
}

// Config wires the River client.
type Config struct {
	Pool     *pgxpool.Pool
	Prices   *prices.Service
	Registry *source.Registry
	Billing  *billing.Service
	SMS      notify.SMS    // nil: no reminders (SMS_PROVIDER=none)
	PlansURL string        // link in reminder messages
	WebURL   string        // links in price alerts
	USDRate  USDRateConfig // dollar price from ArzDigital; empty APIKey = job off
	Log      *slog.Logger
	// RiverLog receives River's own logs (keep it at warn: River is chatty at debug/info).
	RiverLog *slog.Logger
}

// NewClient builds the River client with one periodic fetch job per active, fetchable source.
func NewClient(ctx context.Context, c Config) (*river.Client[pgx.Tx], error) {
	workers := river.NewWorkers()
	river.AddWorker(workers, &FetchWorker{Pool: c.Pool, Prices: c.Prices, Registry: c.Registry, Log: c.Log})
	river.AddWorker(workers, &CleanupWorker{Pool: c.Pool, Log: c.Log})
	river.AddWorker(workers, &ExpireOrdersWorker{Billing: c.Billing, Log: c.Log})
	river.AddWorker(workers, &RemindWorker{Billing: c.Billing, SMS: c.SMS, PlansURL: c.PlansURL, Log: c.Log})
	if c.SMS != nil {
		river.AddWorker(workers, &AlertsWorker{Alerts: alerts.NewService(c.Pool, c.SMS, c.WebURL, c.Log), Log: c.Log})
		river.AddWorker(workers, &GreetWorker{Billing: c.Billing, SMS: c.SMS, Log: c.Log})
	}

	if c.USDRate.APIKey != "" {
		river.AddWorker(workers, &USDRateWorker{Pool: c.Pool, Cfg: c.USDRate, HTTP: &http.Client{Timeout: 20 * time.Second}, Log: c.Log})
	}

	sources, err := dbq.New(c.Pool).ListSources(ctx)
	if err != nil {
		return nil, fmt.Errorf("jobs: list sources: %w", err)
	}
	periodic := []*river.PeriodicJob{
		river.NewPeriodicJob(river.PeriodicInterval(24*time.Hour), func() (river.JobArgs, *river.InsertOpts) {
			return CleanupArgs{}, nil
		}, &river.PeriodicJobOpts{ID: "source_runs.cleanup"}),
		river.NewPeriodicJob(river.PeriodicInterval(5*time.Minute), func() (river.JobArgs, *river.InsertOpts) {
			return ExpireOrdersArgs{}, nil
		}, &river.PeriodicJobOpts{ID: "orders.expire", RunOnStart: true}),
	}
	if c.SMS != nil {
		periodic = append(periodic, river.NewPeriodicJob(river.PeriodicInterval(time.Hour), func() (river.JobArgs, *river.InsertOpts) {
			return RemindArgs{}, nil
		}, &river.PeriodicJobOpts{ID: "subscriptions.remind", RunOnStart: true}))
		// Prices update every few seconds at most; checking every minute is timely enough for an SMS.
		periodic = append(periodic, river.NewPeriodicJob(river.PeriodicInterval(time.Minute), func() (river.JobArgs, *river.InsertOpts) {
			return AlertsArgs{}, &river.InsertOpts{UniqueOpts: river.UniqueOpts{ByPeriod: time.Minute}}
		}, &river.PeriodicJobOpts{ID: "alerts.check", RunOnStart: true}))
		// A welcome or a thank-you within a minute of signing up or paying.
		periodic = append(periodic, river.NewPeriodicJob(river.PeriodicInterval(time.Minute), func() (river.JobArgs, *river.InsertOpts) {
			return GreetArgs{}, &river.InsertOpts{UniqueOpts: river.UniqueOpts{ByPeriod: time.Minute}}
		}, &river.PeriodicJobOpts{ID: "users.greet", RunOnStart: true}))
	}
	if c.USDRate.APIKey != "" {
		periodic = append(periodic, river.NewPeriodicJob(river.PeriodicInterval(10*time.Minute), func() (river.JobArgs, *river.InsertOpts) {
			return USDRateArgs{}, nil
		}, &river.PeriodicJobOpts{ID: "usd_rate.refresh", RunOnStart: true}))
	}
	for _, s := range sources {
		if !s.Active || s.Provider == source.ProviderManual {
			continue
		}
		if _, err := c.Registry.New(s.Provider, s.Config, source.Deps{}); err != nil {
			// Unknown provider (e.g. demo in production) or bad config: skip it, but say so loudly.
			c.Log.ErrorContext(ctx, "source disabled: cannot build adapter", "source", s.Slug, "provider", s.Provider, "err", err)
			continue
		}
		slug := s.Slug
		periodic = append(periodic, river.NewPeriodicJob(
			river.PeriodicInterval(time.Duration(s.FetchIntervalS)*time.Second),
			func() (river.JobArgs, *river.InsertOpts) { return FetchArgs{Source: slug}, nil },
			&river.PeriodicJobOpts{ID: "prices.fetch." + slug, RunOnStart: true},
		))
		c.Log.InfoContext(ctx, "source scheduled", "source", slug, "provider", s.Provider, "every_s", s.FetchIntervalS)
	}

	client, err := river.NewClient(riverpgxv5.New(c.Pool), &river.Config{
		Schema:       Schema,
		Logger:       c.RiverLog,
		Queues:       map[string]river.QueueConfig{river.QueueDefault: {MaxWorkers: 4}},
		Workers:      workers,
		PeriodicJobs: periodic,
	})
	if err != nil {
		return nil, fmt.Errorf("jobs: river client: %w", err)
	}
	return client, nil
}

func truncate(s string, n int) string {
	if len(s) <= n {
		return s
	}
	return s[:n]
}

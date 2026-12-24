package alerts

import (
	"context"
	"errors"
	"fmt"
	"sort"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/notify"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/jalali"
	"github.com/alanfelez/alanfelez/services/api/internal/prices"
)

// Automatic Gold SMS by metal (client, 2026-11-04; owner OK'd). World prices never count. Three kinds, each its own SMS:
//   - ime_update: IME prices of a metal were updated; for the metals ticked at sign-up and the metals chosen for SMS
//   - price_update: market (free) prices of a metal were updated; for the metals chosen for SMS only
//   - price_move: an IME or market price moved 10 % or more against the previous day; for the metals chosen for SMS only
//
// No daily cap per user any more (client, 2026-11-04); the daily SMS budget (site setting "sms") still stops everything.
const (
	// UpdateQuiet is how long a metal's prices in one market must stay unchanged before its "updated" SMS goes out, so
	// a staff member entering 15 products sends one SMS, not 15.
	UpdateQuiet = 15 * time.Minute
	// BigMoveBp is the move against the previous day that sends an alert (10 %, up or down), once per price entered.
	BigMoveBp = 1000
	// MoveWindow is how old a price entry may be and still get its move alert: longer than the night pause, short
	// enough that old entries never alert when this rule or a subscriber is new.
	MoveWindow = 36 * time.Hour
	// QuietFrom is the Tehran hour the night pause starts: nothing is sent until QuietUntil, when what's due goes out.
	QuietFrom = 22
	// QuietUntil is the Tehran hour the night pause ends.
	QuietUntil = 8
)

// autoLockKey is the Postgres advisory lock that keeps Auto to one run at a time (any fixed number unique in the app).
const autoLockKey int64 = 0x616c657274 // "alert"

// Template ids (sms_templates texts and sms.ir templates).
const (
	tmplIme    = "ime_update"   // {metal} {count}; sms.ir: METAL, COUNT
	tmplUpdate = "price_update" // {metal} {count}; sms.ir: METAL, COUNT
	tmplMove   = "price_move"   // {product} {price} {change}; sms.ir: the price_alert template (PRODUCT, PRICE, CHANGE)
	// Several products of one metal moved: one SMS listing the biggest MaxMoveLines (client, 2026-12-19). Body only for
	// logs and the template text; sms.ir template price_alert_list (id 540917, owner 2026-12-22): METAL, COUNT, LINE1..LINE3.
	tmplMoveList = "price_move_list" // {metal} {count} {lines}
	// tmplMoveListSMS is the sms.ir template of the list SMS (METAL, COUNT, LINE1..LINE3).
	tmplMoveListSMS = "price_alert_list"
	// MaxMoveLines is how many products the list SMS names (the biggest moves); COUNT says how many moved in all.
	MaxMoveLines = 3
)

var autoDefaults = map[string]map[string]string{
	tmplIme:      {"fa": "الان\u200cفلز - به\u200cروزرسانی قیمت بورس کالا\nفلز: {metal}\nتعداد محصولات: {count}", "en": "Alan Felez: {metal} IME prices updated ({count} products)"},
	tmplUpdate:   {"fa": "الان\u200cفلز - به\u200cروزرسانی قیمت بازار\nفلز: {metal}\nتعداد محصولات: {count}", "en": "Alan Felez: {metal} market prices updated ({count} products)"},
	tmplMoveList: {"fa": "الان\u200cفلز - هشدار نوسان شدید\nفلز: {metal}\nتعداد محصولات: {count}\n{lines}", "en": "Alan Felez - sharp moves in {metal} ({count} products)\n{lines}"},
	tmplMove:     {"fa": "الان\u200cفلز - هشدار نوسان شدید\nکالا: {product}\nقیمت: {price}\nتغییر: {change}", "en": "Alan Felez price alert: {product} {price} ({change})"},
}

// Quiet reports whether t falls in the night pause (Tehran time).
func Quiet(t time.Time) bool {
	h := t.In(prices.Tehran).Hour()
	return h >= QuietFrom || h < QuietUntil
}

// BatchReady reports whether a metal whose last price change was at last can be announced at now.
func BatchReady(last, now time.Time) bool { return now.Sub(last) >= UpdateQuiet }

// Auto sends the automatic Gold SMS: "prices updated" per metal batch and the 10 % move alerts. Safe to run every
// minute: cursors, dedupe keys and daily caps keep each message to once.
func (s *Service) Auto(ctx context.Context) (sent int, err error) {
	// One run at a time: a run still sending when the next minute's job starts would find the same SMS not yet logged
	// and send it again (client, 2026-11-17: the IME "updated" SMS came twice). The lock lives on this connection.
	conn, err := s.pool.Acquire(ctx)
	if err != nil {
		return 0, fmt.Errorf("alerts: connection: %w", err)
	}
	defer conn.Release()
	var mine bool
	if err := conn.QueryRow(ctx, "SELECT pg_try_advisory_lock($1)", autoLockKey).Scan(&mine); err != nil {
		return 0, fmt.Errorf("alerts: lock: %w", err)
	}
	if !mine {
		return 0, nil // the previous run is still busy; it sends what is due
	}
	defer func() {
		if _, err := conn.Exec(context.WithoutCancel(ctx), "SELECT pg_advisory_unlock($1)", autoLockKey); err != nil {
			s.log.WarnContext(ctx, "alerts: unlock", "err", err)
		}
	}()
	dbNow, err := dbq.New(s.pool).DBNow(ctx)
	if err != nil {
		return 0, fmt.Errorf("alerts: db time: %w", err)
	}
	return s.AutoAt(ctx, dbNow.Time.UTC())
}

// AutoAt is Auto as if it were now (tests: quiet hours and the batch wait depend on the time of day).
func (s *Service) AutoAt(ctx context.Context, now time.Time) (sent int, err error) {
	q := dbq.New(s.pool)
	if Quiet(now) {
		return 0, nil
	}
	if over, err := s.overBudget(ctx, q, tehranMidnight(now)); err != nil || over {
		return 0, err
	}
	limits, err := LoadLimits(ctx, q)
	if err != nil {
		return 0, err
	}
	perUser := userCap{limitRial: limits.PerUserDailyRial, since: tehranMidnight(now)}
	if err := q.InitPriceUpdateCursors(ctx); err != nil {
		return 0, fmt.Errorf("alerts: cursors: %w", err)
	}
	texts := autoTexts(ctx, q)
	gold := map[pgtype.UUID]bool{}
	isGold := func(u pgtype.UUID) (bool, error) {
		if v, ok := gold[u]; ok {
			return v, nil
		}
		v, err := s.allowed(ctx, q, u)
		gold[u] = v
		return v, err
	}

	// 1. Moves of 10 % or more against the previous day, once per price entered. First, so that a batch due in the
	// same run (after the night pause) already knows which products had their alert.
	moves, err := q.BigDailyMoves(ctx, dbq.BigDailyMovesParams{MinBp: BigMoveBp, Since: pgtype.Timestamptz{Time: now.Add(-MoveWindow), Valid: true}})
	if err != nil {
		return sent, fmt.Errorf("alerts: moves: %w", err)
	}
	var subs []dbq.SmsMetalSubscribersRow
	if len(moves) > 0 {
		if subs, err = q.SmsMetalSubscribers(ctx, pgtype.Int2{}); err != nil {
			return sent, fmt.Errorf("alerts: subscribers: %w", err)
		}
	}
	// One SMS per member and metal (client, 2026-12-19: members complained of one SMS per product).
	for _, u := range subs {
		var mine []dbq.BigDailyMovesRow
		for _, m := range moves {
			if m.MetalID == u.MetalID {
				mine = append(mine, m)
			}
		}
		if len(mine) == 0 {
			continue
		}
		if ok, err := isGold(u.UserID); err != nil || !ok {
			if err != nil {
				return sent, err
			}
			continue
		}
		// Only the moves the member hasn't been told about: newer than the last move SMS of this metal.
		last, err := q.LastMoveAlertPoint(ctx, dbq.LastMoveAlertPointParams{UserID: u.UserID, MetalID: int32(u.MetalID)})
		if err != nil {
			return sent, fmt.Errorf("alerts: last move alert: %w", err)
		}
		var fresh []dbq.BigDailyMovesRow
		var newest int64
		for _, m := range mine {
			if m.PointID > last {
				fresh = append(fresh, m)
				newest = max(newest, m.PointID)
			}
		}
		if len(fresh) == 0 {
			continue
		}
		lang := langOf(u.Locale)
		key := fmt.Sprintf("%s:%s:m%d:%d", tmplMove, uuid.UUID(u.UserID.Bytes), u.MetalID, newest)
		ok, _, err := s.deliver(ctx, q, perUser, u.UserID, u.PhoneE164.String, key, tmplMove, moveMessage(texts, fresh, lang))
		if err != nil {
			return sent, err
		}
		if ok {
			sent++
		}
	}

	// 2. "Updated", one SMS per metal, market and batch, counting only the products the user hasn't just had a move
	// alert for; none left = no SMS (client, 2026-10-27: no second SMS for the same change). IME goes to the metals
	// ticked at sign-up and the ones chosen for SMS, the market to the chosen ones only (client, 2026-11-04).
	changes, err := q.MetalPriceChanges(ctx)
	if err != nil {
		return sent, fmt.Errorf("alerts: price changes: %w", err)
	}
	for _, c := range changes {
		if !BatchReady(c.LastChange.Time, now) {
			continue
		}
		type sub struct {
			id     pgtype.UUID
			phone  string
			locale string
		}
		var list []sub
		tmpl := tmplUpdate
		if c.Market == "ime" {
			tmpl = tmplIme
			rows, err := q.ImeSmsSubscribers(ctx, dbq.ImeSmsSubscribersParams{MetalSlug: c.MetalSlug, MetalID: c.MetalID})
			if err != nil {
				return sent, fmt.Errorf("alerts: ime subscribers: %w", err)
			}
			for _, r := range rows {
				list = append(list, sub{r.UserID, r.PhoneE164.String, r.Locale})
			}
		} else {
			rows, err := q.SmsMetalSubscribers(ctx, pgtype.Int2{Int16: c.MetalID, Valid: true})
			if err != nil {
				return sent, fmt.Errorf("alerts: subscribers: %w", err)
			}
			for _, r := range rows {
				list = append(list, sub{r.UserID, r.PhoneE164.String, r.Locale})
			}
		}
		retryLater := false
		for _, u := range list {
			if ok, err := isGold(u.id); err != nil || !ok {
				if err != nil {
					return sent, err
				}
				continue
			}
			changed, err := q.UncoveredPriceChanges(ctx, dbq.UncoveredPriceChangesParams{Market: c.Market, MetalID: c.MetalID, UserID: u.id, MinBp: BigMoveBp})
			if err != nil {
				return sent, fmt.Errorf("alerts: uncovered changes: %w", err)
			}
			if changed == 0 {
				continue
			}
			lang := langOf(u.locale)
			metal := c.MetalFa
			if lang == "en" && c.MetalEn.Valid && c.MetalEn.String != "" {
				metal = c.MetalEn.String
			}
			count := fmt.Sprint(changed)
			if lang == "fa" {
				count = jalali.Digits(count)
			}
			body := strings.NewReplacer("{metal}", metal, "{count}", count).Replace(texts[tmpl][lang])
			// Keyed by the phone, not the account: two accounts with one number get one SMS per batch.
			key := fmt.Sprintf("%s:%s:%d:%d", tmpl, u.phone, c.MetalID, c.LastChange.Time.UnixMicro())
			ok, again, err := s.deliver(ctx, q, perUser, u.id, u.phone, key, tmpl, notify.Message{
				Template: tmpl, Body: body, Params: []notify.Param{{Name: "METAL", Value: metal}, {Name: "COUNT", Value: count}},
			})
			if err != nil {
				return sent, err
			}
			if ok {
				sent++
			}
			retryLater = retryLater || again
		}
		if retryLater {
			continue // a send failed for a temporary reason: the cursor stays, the next run tries the missing ones again
		}
		if err := q.SetPriceUpdateCursor(ctx, dbq.SetPriceUpdateCursorParams{MetalID: c.MetalID, Market: c.Market, Through: c.LastChange}); err != nil {
			return sent, fmt.Errorf("alerts: cursor: %w", err)
		}
	}

	return sent, nil
}

// userCap is one member's daily price-SMS limit for this run (0 = none), counted from the Tehran midnight since.
type userCap struct {
	limitRial int64
	since     time.Time
}

// Retries of an SMS that failed for a temporary reason (sms.ir unreachable or busy, no credit): up to MaxTries attempts,
// RetryAfter apart. Each failed attempt is logged under "<key>#tryN"; the final outcome is logged under the key itself,
// which is what stops any further sending. A refusal of the message itself is final at once.
const (
	MaxTries   = 3
	RetryAfter = 10 * time.Minute
)

// deliver sends one SMS unless its dedupe key was used or the member's daily limit is reached, and logs it in app.notifications.
// again is true when the send failed for a temporary reason and will be tried again by a later run.
func (s *Service) deliver(ctx context.Context, q *dbq.Queries, limit userCap, user pgtype.UUID, phone, key, template string, m notify.Message) (sent, again bool, err error) {
	if !notify.Configured(s.sms, m.Template) {
		return false, false, nil // its sms.ir template isn't approved yet
	}
	if limit.limitRial > 0 {
		spent, err := q.UserSMSCostSince(ctx, dbq.UserSMSCostSinceParams{UserID: user, Since: pgtype.Timestamptz{Time: limit.since, Valid: true}})
		if err != nil {
			return false, false, fmt.Errorf("alerts: member spend: %w", err)
		}
		if spent >= limit.limitRial {
			return false, false, nil // this member's daily SMS limit is reached; the rest waits for tomorrow's changes
		}
	}
	if done, err := q.NotificationSent(ctx, key); err != nil {
		return false, false, fmt.Errorf("alerts: dedupe: %w", err)
	} else if done {
		return false, false, nil
	}
	tries, err := q.NotificationTries(ctx, key)
	if err != nil {
		return false, false, fmt.Errorf("alerts: tries: %w", err)
	}
	if tries.Tries > 0 && time.Since(tries.LastTry.Time) < RetryAfter {
		return false, true, nil // the last attempt failed a moment ago: wait before the next one
	}
	cost, sendErr := s.sms.Send(ctx, phone, m)
	row := dbq.InsertNotificationParams{
		UserID: user, Template: template, Recipient: phone, Body: m.Body, Status: "sent",
		Provider: s.sms.Name(), CostRial: int32(min(cost, 1_000_000)), DedupeKey: key, //nolint:gosec // bounded
	}
	if sendErr != nil {
		row.Status, row.Error = "failed", pgtype.Text{String: sendErr.Error(), Valid: true}
		s.log.WarnContext(ctx, "price SMS failed", "template", template, "err", sendErr)
		if notify.IsTemporary(sendErr) && int(tries.Tries)+1 < MaxTries {
			row.DedupeKey = fmt.Sprintf("%s#try%d", key, tries.Tries+1)
			again = true
		}
	}
	if _, err := q.InsertNotification(ctx, row); err != nil && !isNoRows(err) {
		return false, false, fmt.Errorf("alerts: log notification: %w", err)
	}
	return sendErr == nil, again, nil
}

// autoTexts are the sms_templates texts, with defaults for the ones the setting lacks.
func autoTexts(ctx context.Context, q *dbq.Queries) localized {
	t := localized{}
	if raw, err := templatesRaw(ctx, q); err == nil {
		t = raw
	}
	for id, def := range autoDefaults {
		if t[id] == nil {
			t[id] = map[string]string{}
		}
		for _, lang := range []string{"fa", "en"} {
			if t[id][lang] == "" {
				t[id][lang] = def[lang]
			}
		}
	}
	return t
}

func langOf(locale string) string {
	if locale == "en" {
		return "en"
	}
	return "fa"
}

func isNoRows(err error) bool { return errors.Is(err, pgx.ErrNoRows) }

// moveMessage builds the big-move SMS for one metal: a single product keeps the per-product message (price and change);
// several give the metal, how many moved and the MaxMoveLines biggest moves, one «name change» line each.
func moveMessage(texts map[string]map[string]string, moves []dbq.BigDailyMovesRow, lang string) notify.Message {
	name := func(m dbq.BigDailyMovesRow) string {
		if lang == "en" && m.ProductEn.Valid && m.ProductEn.String != "" {
			return m.ProductEn.String
		}
		return m.ProductFa
	}
	bp := func(m dbq.BigDailyMovesRow) int64 {
		ch, _ := prices.ChangeFrom(&m.PrevCloseMinor, m.PriceMinor)
		return ch.Bp
	}
	if len(moves) == 1 {
		m := moves[0]
		price, change := FormatPrice(m.PriceMinor, m.Currency, m.Unit, lang), FormatBp(bp(m), lang)
		smsTemplate, productParams := ProductParams(name(m))
		return notify.Message{
			Template: smsTemplate,
			Body:     strings.NewReplacer("{product}", name(m), "{price}", price, "{change}", change).Replace(texts[tmplMove][lang]),
			Params:   append(productParams, notify.Param{Name: "PRICE", Value: FitParam(price)}, notify.Param{Name: "CHANGE", Value: FitParam(change)}),
		}
	}
	sorted := append([]dbq.BigDailyMovesRow(nil), moves...)
	sort.SliceStable(sorted, func(i, j int) bool { return abs64(bp(sorted[i])) > abs64(bp(sorted[j])) })
	shown := sorted[:min(len(sorted), MaxMoveLines)]
	metal := shown[0].MetalFa
	if lang == "en" && shown[0].MetalEn.Valid && shown[0].MetalEn.String != "" {
		metal = shown[0].MetalEn.String
	}
	count := fmt.Sprint(len(sorted))
	if lang == "fa" {
		count = jalali.Digits(count)
	}
	params := []notify.Param{{Name: "METAL", Value: FitParam(metal)}, {Name: "COUNT", Value: count}}
	var lines []string
	for i, m := range shown {
		line := MoveLine(shown[0].MetalFa, name(m), shortChange(bp(m), lang))
		lines = append(lines, line)
		params = append(params, notify.Param{Name: fmt.Sprintf("LINE%d", i+1), Value: line})
	}
	body := strings.NewReplacer("{metal}", metal, "{count}", count, "{lines}", strings.Join(lines, "\n")).Replace(texts[tmplMoveList][lang])
	// The template always has MaxMoveLines lines: fewer moves leave a dash (sms.ir takes no empty value).
	for i := len(shown); i < MaxMoveLines; i++ {
		params = append(params, notify.Param{Name: fmt.Sprintf("LINE%d", i+1), Value: "-"})
	}
	return notify.Message{Template: tmplMoveListSMS, Body: body, Params: params}
}

// shortChange is a change of the list SMS in whole percent («+۱۲٪»): the two decimals cost the product name four letters.
func shortChange(bp int64, lang string) string {
	s := fmt.Sprintf("%+d%%", (abs64(bp)+50)/100)
	if bp < 0 {
		s = "−" + s[1:]
	}
	if lang == "fa" {
		s = strings.Replace(jalali.Digits(s), "%", "٪", 1)
	}
	return s
}

func abs64(v int64) int64 {
	if v < 0 {
		return -v
	}
	return v
}

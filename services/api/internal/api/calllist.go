package api

import (
	"bytes"
	"context"
	"encoding/csv"
	"fmt"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/visits"
)

// «لیست تماس» (owner, 2026-12-10): each day the sales team gets the people to call: who bought a plan N days ago (what do
// they think?), whose plan ends in N days (will they renew?), who signed up N days ago and never bought. Nobody works on
// Friday, so a Thursday's list also holds what Friday's list would have been.

// callRange is the event days a list for `day` covers: day+offset, and on a Thursday also Friday's day+1+offset.
// offset is -N (bought, nobuy: N days ago) or +N (ending: in N days).
func callRange(day time.Time, offset int) (from, to time.Time) {
	from = day.AddDate(0, 0, offset)
	to = from
	if day.Weekday() == time.Thursday {
		to = from.AddDate(0, 0, 1)
	}
	return from, to
}

// callList is the list for a tab, N days and a Tehran day, ready for JSON or CSV.
func (s *Server) callList(ctx context.Context, tab CallListTab, days int, day time.Time) ([]CallListItem, error) {
	offset := -days
	if tab == CallListTabEnding {
		offset = days
	}
	from, to := callRange(day, offset)
	fromD, toD := pgDate(from), pgDate(to)
	var out []CallListItem
	add := func(it CallListItem) {
		it.FromFriday = it.EventDay.After(from)
		out = append(out, it)
	}
	switch tab {
	case CallListTabBought:
		rows, err := s.q.CallListBought(ctx, dbq.CallListBoughtParams{FromDay: fromD, ToDay: toD})
		if err != nil {
			return nil, fmt.Errorf("call list bought: %w", err)
		}
		for _, r := range rows {
			add(callItem(r.ID, r.Username, r.FirstName, r.LastName, r.Company, r.Province, r.Activity, r.Metals, r.SignupSource, r.CreatedAt, r.LastSeenAt,
				r.EventDay, r.NoteBody, r.NoteOutcome, r.NoteAt, r.NoteAuthor).withPlan(r.PlanCode, r.StartsAt, r.EndsAt, r.Origin, r.OrderKind, r.AmountRial, r.Renewed))
		}
	case CallListTabEnding:
		rows, err := s.q.CallListEnding(ctx, dbq.CallListEndingParams{FromDay: fromD, ToDay: toD})
		if err != nil {
			return nil, fmt.Errorf("call list ending: %w", err)
		}
		for _, r := range rows {
			add(callItem(r.ID, r.Username, r.FirstName, r.LastName, r.Company, r.Province, r.Activity, r.Metals, r.SignupSource, r.CreatedAt, r.LastSeenAt,
				r.EventDay, r.NoteBody, r.NoteOutcome, r.NoteAt, r.NoteAuthor).withPlan(r.PlanCode, r.StartsAt, r.EndsAt, r.Origin, r.OrderKind, r.AmountRial, r.Renewed))
		}
	default:
		rows, err := s.q.CallListNoPurchase(ctx, dbq.CallListNoPurchaseParams{FromDay: fromD, ToDay: toD})
		if err != nil {
			return nil, fmt.Errorf("call list nobuy: %w", err)
		}
		for _, r := range rows {
			add(callItem(r.ID, r.Username, r.FirstName, r.LastName, r.Company, r.Province, r.Activity, r.Metals, r.SignupSource, r.CreatedAt, r.LastSeenAt,
				r.EventDay, r.NoteBody, r.NoteOutcome, r.NoteAt, r.NoteAuthor).CallListItem)
		}
	}
	if out == nil {
		out = []CallListItem{}
	}
	return out, nil
}

type callItemT struct{ CallListItem }

func (c callItemT) withPlan(plan string, starts, ends pgtype.Timestamptz, origin string, kind pgtype.Text, amount int64, renewed bool) CallListItem {
	it := c.CallListItem
	it.Plan = strp(plan)
	if starts.Valid {
		t := starts.Time.UTC()
		it.StartsAt = &t
	}
	if ends.Valid {
		t := ends.Time.UTC()
		it.EndsAt = &t
	}
	o := CallListItemOrigin(origin)
	it.Origin = &o
	it.OrderKind = textp(kind)
	if amount > 0 {
		it.AmountRial = &amount
	}
	it.Renewed = renewed
	return it
}

func callItem(id pgtype.UUID, mobile string, first, last, company, province, activity pgtype.Text, metals []string, source pgtype.Text,
	created, seen pgtype.Timestamptz, eventDay pgtype.Date, note string, outcome pgtype.Text, noteAt pgtype.Timestamptz, noteBy string) callItemT {
	if metals == nil {
		metals = []string{}
	}
	it := CallListItem{
		UserId: uuid.UUID(id.Bytes), Mobile: mobile, Name: fullName(first, last), Company: textp(company), Province: textp(province),
		Activity: textp(activity), Metals: metals, Source: textp(source), CreatedAt: created.Time.UTC(), LastSeenAt: seen.Time.UTC(),
		EventDay: openapi_types.Date{Time: eventDay.Time},
	}
	if note != "" {
		it.LastNote = &note
		it.LastNoteBy = &noteBy
		t := noteAt.Time.UTC()
		it.LastNoteAt = &t
	}
	if outcome.Valid {
		o := CallOutcome(outcome.String)
		it.LastOutcome = &o
	}
	return callItemT{it}
}

// callListQuery checks the tab, days and day of a request. day defaults to today (Tehran).
func callListQuery(tab CallListTab, days *int, date *openapi_types.Date) (int, time.Time, bool) {
	if !tab.Valid() {
		return 0, time.Time{}, false
	}
	n := 15
	if days != nil {
		n = *days
	}
	if n < 0 || n > 365 {
		return 0, time.Time{}, false
	}
	day := visits.Day(time.Now())
	if date != nil {
		day = date.Time
	}
	return n, day, true
}

// AdminCallList returns the people to call on a day (staff).
func (s *Server) AdminCallList(ctx context.Context, req AdminCallListRequestObject) (AdminCallListResponseObject, error) {
	type bad = AdminCallListdefaultApplicationProblemPlusJSONResponse
	if _, pr := requireRoles(ctx, rolesRead...); pr != nil {
		return fail[bad](*pr), nil
	}
	n, day, ok := callListQuery(CallListTab(req.Params.Tab), req.Params.Days, req.Params.Date)
	if !ok {
		return fail[bad](badRequest(ctx, "tab is bought, ending or nobuy; days 0–365")), nil
	}
	items, err := s.callList(ctx, CallListTab(req.Params.Tab), n, day)
	if err != nil {
		return nil, err
	}
	return AdminCallList200JSONResponse{Day: openapi_types.Date{Time: day}, Items: items}, nil
}

// AdminExportCallList is the same list as a CSV file for Excel (staff, audited).
func (s *Server) AdminExportCallList(ctx context.Context, req AdminExportCallListRequestObject) (AdminExportCallListResponseObject, error) {
	type bad = AdminExportCallListdefaultApplicationProblemPlusJSONResponse
	p, pr := requireRoles(ctx, rolesRead...)
	if pr != nil {
		return fail[bad](*pr), nil
	}
	tab := CallListTab(req.Params.Tab)
	n, day, ok := callListQuery(tab, req.Params.Days, req.Params.Date)
	if !ok {
		return fail[bad](badRequest(ctx, "tab is bought, ending or nobuy; days 0–365")), nil
	}
	items, err := s.callList(ctx, tab, n, day)
	if err != nil {
		return nil, err
	}
	en := req.Params.AcceptLanguage != nil && *req.Params.AcceptLanguage == "en"
	l := labelsFor(en)
	metals, err := s.q.ListMetals(ctx)
	if err != nil {
		return nil, fmt.Errorf("call list metals: %w", err)
	}
	metalName := map[string]string{}
	for _, m := range metals {
		metalName[m.Slug] = pick(en, m.NameFa, m.NameEn)
	}
	var buf bytes.Buffer
	buf.WriteString("\xef\xbb\xbf")
	w := csv.NewWriter(&buf)
	_ = w.Write(callCSVHeader(en, tab))
	for _, it := range items {
		_ = w.Write(callCSVRow(en, l, tab, it, metalName))
	}
	w.Flush()
	if err := w.Error(); err != nil {
		return nil, fmt.Errorf("call list csv: %w", err)
	}
	if err := s.tx(ctx, func(q *dbq.Queries) error {
		return audit.Write(ctx, q, actorOf(ctx, p), audit.Entry{Action: "calllist.export", Entity: "user", Data: map[string]any{"tab": string(tab), "days": n, "rows": len(items)}})
	}); err != nil {
		return nil, fmt.Errorf("call list audit: %w", err)
	}
	disp := `attachment; filename="call-list-` + string(tab) + "-" + day.Format(time.DateOnly) + `.csv"`
	return AdminExportCallList200TextcsvResponse{Body: &buf, ContentLength: int64(buf.Len()), Headers: AdminExportCallList200ResponseHeaders{ContentDisposition: &disp}}, nil
}

var callOutcomeFa = map[CallOutcome]string{"answered": "جواب داد", "no_answer": "جواب نداد", "will_renew": "تمدید می\u200cکند", "wont_renew": "تمدید نمی\u200cکند", "call_back": "بعداً زنگ بزنید"}
var callOutcomeEn = map[CallOutcome]string{"answered": "Answered", "no_answer": "No answer", "will_renew": "Will renew", "wont_renew": "Won't renew", "call_back": "Call back"}

func callCSVHeader(en bool, tab CallListTab) []string {
	h := []string{"موبایل", "نام", "شرکت", "استان", "زمینه فعالیت", "فلزها", "منبع ورود", "تاریخ ثبت\u200cنام", "آخرین حضور"}
	if en {
		h = []string{"Mobile", "Name", "Company", "Province", "Activity", "Metals", "Came from", "Signed up", "Last seen"}
	}
	if tab != CallListTabNobuy {
		if en {
			h = append(h, "Plan", "Plan starts", "Plan ends", "How", "Paid (Toman)", "Renewed")
		} else {
			h = append(h, "اشتراک", "شروع", "پایان", "نوع", "مبلغ (تومان)", "تمدید شده")
		}
	}
	if en {
		return append(h, "From Friday", "Last call result", "Last note", "By", "When")
	}
	return append(h, "از لیست جمعه", "نتیجهٔ آخرین تماس", "آخرین یادداشت", "ثبت\u200cکننده", "زمان یادداشت")
}

func callCSVRow(en bool, l csvLabels, tab CallListTab, it CallListItem, metalName map[string]string) []string {
	yes, no := "بله", "خیر"
	sep := "، "
	if en {
		yes, no, sep = "Yes", "No", ", "
	}
	names := make([]string, 0, len(it.Metals))
	for _, m := range it.Metals {
		names = append(names, orElse(strp(metalName[m]), m))
	}
	r := []string{it.Mobile, it.Name, orElse(it.Company, ""), orElse(it.Province, ""), l.activity(orElse(it.Activity, "")), strings.Join(names, sep),
		orElse(it.Source, ""), l.when(it.CreatedAt), l.when(it.LastSeenAt)}
	if tab != CallListTabNobuy {
		var starts, ends, how, paid string
		if it.StartsAt != nil {
			starts = l.when(*it.StartsAt)
		}
		if it.EndsAt != nil {
			ends = l.when(*it.EndsAt)
		}
		if it.Origin != nil {
			how = string(*it.Origin)
			if it.OrderKind != nil {
				how = *it.OrderKind
			}
		}
		if it.AmountRial != nil {
			paid = fmt.Sprint(*it.AmountRial / 10)
		}
		r = append(r, l.plan[orElse(it.Plan, "")], starts, ends, how, paid, map[bool]string{true: yes, false: no}[it.Renewed])
	}
	outcome := ""
	if it.LastOutcome != nil {
		outcome = callOutcomeFa[*it.LastOutcome]
		if en {
			outcome = callOutcomeEn[*it.LastOutcome]
		}
	}
	var note, by, at string
	if it.LastNote != nil {
		note, by, at = *it.LastNote, orElse(it.LastNoteBy, ""), l.when(*it.LastNoteAt)
	}
	return append(r, map[bool]string{true: yes, false: no}[it.FromFriday], outcome, note, by, at)
}

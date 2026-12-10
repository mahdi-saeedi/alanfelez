package api

import (
	"context"
	"fmt"
	"strings"
	"time"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/alanfelez/alanfelez/services/api/internal/audit"
	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/jalali"
	"github.com/alanfelez/alanfelez/services/api/internal/platform/xlsx"
)

// «گزارش دوره\u200cای» (owner, 2026-12-10): for a period the staff picks, how many signed up and bought (per plan, new or
// renewal), what was looked at most (metals, sections, products), as one Excel file with a sheet for each.

var (
	kindFa   = map[string]string{"new": "جدید", "renewal": "تمدید", "upgrade": "ارتقا", "downgrade": "کاهش پلن", "sms_addon": "فلز پیامک"}
	kindEn   = map[string]string{"new": "New", "renewal": "Renewal", "upgrade": "Upgrade", "downgrade": "Downgrade", "sms_addon": "SMS metal"}
	periodFa = map[string]string{"month": "ماهانه", "quarter": "سه\u200cماهه", "year": "سالانه"}
	periodEn = map[string]string{"month": "Monthly", "quarter": "Quarterly", "year": "Yearly"}
)

func (s *Server) periodReport(ctx context.Context, from, to time.Time) (PeriodReport, error) {
	out := PeriodReport{From: openapi_types.Date{Time: from}, To: openapi_types.Date{Time: to}}
	f, t := pgDate(from), pgDate(to)
	tot, err := s.q.PeriodTotals(ctx, dbq.PeriodTotalsParams{FromDay: f, ToDay: t})
	if err != nil {
		return out, fmt.Errorf("period totals: %w", err)
	}
	out.Signups, out.Buyers, out.RefundsRial = tot.Signups, tot.Buyers, tot.RefundsRial
	rows, err := s.q.PeriodPlanSummary(ctx, dbq.PeriodPlanSummaryParams{FromDay: f, ToDay: t})
	if err != nil {
		return out, fmt.Errorf("period plans: %w", err)
	}
	out.Plans = make([]struct {
		AmountRial int64  `json:"amountRial"`
		Buyers     int64  `json:"buyers"`
		Kind       string `json:"kind"`
		Orders     int64  `json:"orders"`
		Plan       string `json:"plan"`
	}, 0, len(rows))
	for _, r := range rows {
		out.Orders += r.Orders
		out.RevenueRial += r.AmountRial
		out.Plans = append(out.Plans, struct {
			AmountRial int64  `json:"amountRial"`
			Buyers     int64  `json:"buyers"`
			Kind       string `json:"kind"`
			Orders     int64  `json:"orders"`
			Plan       string `json:"plan"`
		}{AmountRial: r.AmountRial, Buyers: r.Buyers, Kind: r.Kind, Orders: r.Orders, Plan: r.PlanCode})
	}
	return out, nil
}

// AdminPeriodReport returns the sales summary of a period (staff).
func (s *Server) AdminPeriodReport(ctx context.Context, req AdminPeriodReportRequestObject) (AdminPeriodReportResponseObject, error) {
	type bad = AdminPeriodReportdefaultApplicationProblemPlusJSONResponse
	if _, pr := requireRoles(ctx, rolesRead...); pr != nil {
		return fail[bad](*pr), nil
	}
	from, to, ok := dayRange(req.Params.From, req.Params.To)
	if !ok {
		return fail[bad](badRequest(ctx, "from must not be after to")), nil
	}
	r, err := s.periodReport(ctx, from, to)
	if err != nil {
		return nil, err
	}
	return AdminPeriodReport200JSONResponse(r), nil
}

// AdminExportPeriodReport is the whole report as an .xlsx file (staff, audited).
func (s *Server) AdminExportPeriodReport(ctx context.Context, req AdminExportPeriodReportRequestObject) (AdminExportPeriodReportResponseObject, error) {
	type bad = AdminExportPeriodReportdefaultApplicationProblemPlusJSONResponse
	p, pr := requireRoles(ctx, rolesRead...)
	if pr != nil {
		return fail[bad](*pr), nil
	}
	en := req.Params.AcceptLanguage != nil && *req.Params.AcceptLanguage == "en"
	from, to, ok := dayRange(req.Params.From, req.Params.To)
	if !ok {
		return fail[bad](badRequest(ctx, "from must not be after to")), nil
	}
	sheets, err := s.periodSheets(ctx, from, to, en)
	if err != nil {
		return nil, err
	}
	data, err := xlsx.Write(sheets, !en)
	if err != nil {
		return nil, fmt.Errorf("period report xlsx: %w", err)
	}
	if err := s.tx(ctx, func(q *dbq.Queries) error {
		return audit.Write(ctx, q, actorOf(ctx, p), audit.Entry{Action: "periodreport.export", Entity: "report", Data: map[string]string{"from": from.Format(time.DateOnly), "to": to.Format(time.DateOnly)}})
	}); err != nil {
		return nil, fmt.Errorf("period report audit: %w", err)
	}
	disp := `attachment; filename="report-` + from.Format(time.DateOnly) + "_" + to.Format(time.DateOnly) + `.xlsx"`
	return AdminExportPeriodReport200ApplicationvndOpenxmlformatsOfficedocumentSpreadsheetmlSheetResponse{
		Body: strings.NewReader(string(data)), ContentLength: int64(len(data)), Headers: AdminExportPeriodReport200ResponseHeaders{ContentDisposition: &disp},
	}, nil
}

// periodSheets builds every sheet of the workbook.
func (s *Server) periodSheets(ctx context.Context, from, to time.Time, en bool) ([]xlsx.Sheet, error) {
	l := labelsFor(en)
	t := func(fa, e string) string {
		if en {
			return e
		}
		return fa
	}
	kind, period := kindFa, periodFa
	if en {
		kind, period = kindEn, periodEn
	}
	toman := func(rial int64) int64 { return rial / 10 }
	day := func(d time.Time) string {
		if en {
			return d.Format(time.DateOnly)
		}
		return jalali.Format(d)
	}

	rep, err := s.periodReport(ctx, from, to)
	if err != nil {
		return nil, err
	}
	a, _, err := s.analytics(ctx, &openapi_types.Date{Time: from}, &openapi_types.Date{Time: to}, en)
	if err != nil {
		return nil, err
	}
	sheets := []xlsx.Sheet{}

	// 1. Summary.
	sum := [][]any{{t("شاخص", "Measure"), t("مقدار", "Value")},
		{t("از تاریخ", "From"), day(from)}, {t("تا تاریخ", "To"), day(to)},
		{t("ثبت\u200cنام جدید", "New sign-ups"), rep.Signups}, {t("خریداران (هر نفر یک بار)", "Buyers (each once)"), rep.Buyers},
		{t("تعداد سفارش پرداخت\u200cشده", "Paid orders"), rep.Orders}, {t("درآمد (تومان)", "Revenue (Toman)"), toman(rep.RevenueRial)},
		{t("بازگشت وجه تاییدشده (تومان)", "Approved refunds (Toman)"), toman(rep.RefundsRial)},
		{t("بازدیدکنندهٔ یکتا", "Unique visitors"), a.Funnel.Visitors}, {t("دیدن صفحهٔ اشتراک\u200cها", "Reached the plans page"), a.Funnel.PlansVisitors},
		{t("رسیدن به پرداخت", "Reached checkout"), a.Funnel.CheckoutVisitors}}
	sheets = append(sheets, xlsx.Sheet{Name: t("خلاصه", "Summary"), Rows: sum, Wide: []int{34, 22}})

	// 2. Plans: per plan and kind.
	plans := [][]any{{t("اشتراک", "Plan"), t("نوع", "Kind"), t("تعداد سفارش", "Orders"), t("تعداد خریدار", "Buyers"), t("مبلغ (تومان)", "Amount (Toman)")}}
	for _, r := range rep.Plans {
		plans = append(plans, []any{orElse(strp(l.plan[r.Plan]), r.Plan), orElse(strp(kind[r.Kind]), r.Kind), r.Orders, r.Buyers, toman(r.AmountRial)})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("اشتراک\u200cها", "Plans"), Rows: plans, Wide: []int{16, 16, 14, 14, 18}})

	// 3. Buyers.
	by, err := s.q.PeriodBuyers(ctx, dbq.PeriodBuyersParams{FromDay: pgDate(from), ToDay: pgDate(to)})
	if err != nil {
		return nil, fmt.Errorf("period buyers: %w", err)
	}
	buyers := [][]any{{t("زمان پرداخت", "Paid at"), t("نام", "Name"), t("موبایل", "Mobile"), t("شرکت", "Company"), t("استان", "Province"), t("اشتراک", "Plan"), t("دوره", "Period"), t("نوع", "Kind"), t("مبلغ (تومان)", "Amount (Toman)"), t("وضعیت", "Status"), t("تاریخ ثبت\u200cنام", "Signed up")}}
	for _, r := range by {
		status := t("پرداخت\u200cشده", "Paid")
		if r.Status == "refunded" {
			status = t("بازگشت وجه", "Refunded")
		}
		buyers = append(buyers, []any{l.when(r.PaidAt.Time), fullName(r.FirstName, r.LastName), r.Username, r.Company.String, r.Province.String,
			orElse(strp(l.plan[r.PlanCode]), r.PlanCode), orElse(strp(period[r.Period]), r.Period), orElse(strp(kind[r.Kind]), r.Kind), toman(r.AmountRial), status, l.when(r.SignedUpAt.Time)})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("خریداران", "Buyers"), Rows: buyers, Wide: []int{20, 22, 14, 20, 14, 12, 12, 12, 16, 14, 20}})

	// 4. Sign-ups.
	su, err := s.q.PeriodSignups(ctx, dbq.PeriodSignupsParams{FromDay: pgDate(from), ToDay: pgDate(to)})
	if err != nil {
		return nil, fmt.Errorf("period signups: %w", err)
	}
	metals, err := s.q.ListMetals(ctx)
	if err != nil {
		return nil, fmt.Errorf("period metals: %w", err)
	}
	metalName := map[string]string{}
	for _, m := range metals {
		metalName[m.Slug] = pick(en, m.NameFa, m.NameEn)
	}
	sep, yes, no := "، ", "بله", "خیر"
	if en {
		sep, yes, no = ", ", "Yes", "No"
	}
	signups := [][]any{{t("تاریخ ثبت\u200cنام", "Signed up"), t("نام", "Name"), t("موبایل", "Mobile"), t("شرکت", "Company"), t("استان", "Province"), t("زمینه فعالیت", "Activity"), t("فلزها", "Metals"), t("منبع ورود", "Came from"), t("تاکنون خرید کرده", "Has bought")}}
	for _, r := range su {
		names := make([]string, 0, len(r.Metals))
		for _, m := range r.Metals {
			names = append(names, orElse(strp(metalName[m]), m))
		}
		bought := no
		if r.HasPaid {
			bought = yes
		}
		signups = append(signups, []any{l.when(r.CreatedAt.Time), fullName(r.FirstName, r.LastName), r.Username, r.Company.String, r.Province.String,
			l.activity(r.Activity.String), strings.Join(names, sep), r.SignupSource.String, bought})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("ثبت\u200cنام\u200cها", "Sign-ups"), Rows: signups, Wide: []int{20, 22, 14, 20, 14, 22, 24, 16, 16}})

	// 5-8. What was looked at: metals, sections, products, traffic.
	mt := [][]any{{t("فلز", "Metal"), t("بازدید", "Views"), t("بازدیدکنندهٔ یکتا", "Unique visitors"), t("زمان (دقیقه)", "Time (min)"), t("بازدید دورهٔ قبل", "Views before")}}
	for _, m := range a.Metals {
		mt = append(mt, []any{m.Name, m.Views, m.Visitors, m.Seconds / 60, m.PrevViews})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("فلزها", "Metals"), Rows: mt, Wide: []int{16, 12, 18, 14, 18}})
	sc := [][]any{{t("بخش", "Section"), t("بازدید مهمان", "Guest views"), t("بازدید رایگان", "Free views"), t("بازدید پولی", "Paid views"), t("جمع بازدید", "Total views"), t("بازدیدکنندهٔ یکتا", "Unique visitors")}}
	for _, x := range a.Sections {
		sc = append(sc, []any{orElse(strp(l.sections[x.Section]), x.Section), x.Guest.Views, x.Free.Views, x.Paid.Views, x.Guest.Views + x.Free.Views + x.Paid.Views, x.Visitors})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("بخش\u200cها", "Sections"), Rows: sc, Wide: []int{20, 14, 14, 14, 14, 18}})
	pd := [][]any{{t("ردیف قیمت", "Price row"), t("فلز", "Metal"), t("بازار", "Market"), t("واحد", "Unit"), t("بازدید", "Views"), t("بازدید اعضای پولی", "Paid members' views"), t("بازدیدکنندهٔ یکتا", "Unique visitors"), t("بازدید دورهٔ قبل", "Views before")}}
	for _, x := range a.Products {
		pd = append(pd, []any{x.Product, x.MetalName, x.Market, x.Unit, x.Views, x.PaidViews, x.Visitors, x.PrevViews})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("محصولات", "Products"), Rows: pd, Wide: []int{34, 14, 16, 14, 12, 16, 16, 16}})
	tr := [][]any{{t("منبع", "Source"), t("کمپین", "Campaign"), t("ورود به سایت", "Landings"), t("ثبت\u200cنام", "Sign-ups"), t("خریدار", "Buyers")}}
	for _, x := range a.Traffic {
		tr = append(tr, []any{x.Source, x.Campaign, x.Landings, x.Signups, x.Buyers})
	}
	sheets = append(sheets, xlsx.Sheet{Name: t("منابع ورود", "Traffic"), Rows: tr, Wide: []int{20, 20, 14, 12, 12}})
	return sheets, nil
}

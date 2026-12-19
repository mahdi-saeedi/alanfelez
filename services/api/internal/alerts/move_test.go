package alerts

import (
	"strings"
	"testing"
	"unicode/utf8"

	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

func move(fa string, price, prev int64) dbq.BigDailyMovesRow {
	return dbq.BigDailyMovesRow{ProductFa: fa, MetalFa: "آهن", MetalEn: pgtype.Text{String: "Iron", Valid: true}, Currency: "IRR", Unit: "kg", PriceMinor: price, PrevCloseMinor: prev}
}

func TestMoveMessageList(t *testing.T) {
	texts := autoDefaults
	moves := []dbq.BigDailyMovesRow{
		move("میلگرد ۲", 1120, 1000), move("تیرآهن", 865, 1000), move("ضایعات آهن", 875, 1000),
		move("نبشی", 1100, 1000), move("ورق", 1150, 1000), move("قوطی (تولیدکننده بسیار طولانی)", 1300, 1000),
	}
	m, err := moveMessage(texts, moves, "fa")
	if err != nil {
		t.Fatal(err)
	}
	if m.Template != "price_alert_list_4" || len(m.Params) != 6 {
		t.Fatalf("4 biggest of 6: %s %v", m.Template, m.Params)
	}
	if m.Params[1].Value != "۶" || !strings.Contains(m.Body, "هشدار نوسان شدید") || !strings.Contains(m.Body, "فلز: آهن") {
		t.Fatalf("count and header: %v\n%s", m.Params, m.Body)
	}
	// Biggest first: قوطی +30 %, then تیرآهن −13.5 %, ورق +15 % … by size: 30, 15, 13.5, 12.5.
	if !strings.HasPrefix(m.Params[2].Value, "قوطی") || !strings.HasPrefix(m.Params[3].Value, "ورق") || !strings.HasPrefix(m.Params[4].Value, "تیرآهن") || !strings.HasPrefix(m.Params[5].Value, "ضایعات") {
		t.Fatalf("order: %v", m.Params)
	}
	for _, p := range m.Params {
		if utf8.RuneCountInString(p.Value) > MaxParam {
			t.Fatalf("%s too long: %q", p.Name, p.Value)
		}
	}
	two, _ := moveMessage(texts, moves[:2], "fa")
	if two.Template != "price_alert_list_2" || len(two.Params) != 4 {
		t.Fatalf("two: %s %v", two.Template, two.Params)
	}
	one, _ := moveMessage(texts, moves[:1], "fa")
	if one.Template != "price_alert" {
		t.Fatalf("one product keeps the per-product SMS: %s", one.Template)
	}
}

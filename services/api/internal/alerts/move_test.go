package alerts

import (
	"strings"
	"testing"
	"unicode/utf8"

	"github.com/jackc/pgx/v5/pgtype"

	"github.com/alanfelez/alanfelez/services/api/internal/dbq"
)

func move(fa string, price int64) dbq.BigDailyMovesRow {
	return dbq.BigDailyMovesRow{ProductFa: fa, MetalFa: "آهن", MetalEn: pgtype.Text{String: "Iron", Valid: true}, Currency: "IRR", Unit: "kg", PriceMinor: price, PrevCloseMinor: 1000}
}

func TestMoveMessageList(t *testing.T) {
	texts := autoDefaults
	moves := []dbq.BigDailyMovesRow{
		move("میلگرد ۲", 1120), move("تیرآهن", 865), move("ضایعات آهن", 875),
		move("نبشی", 1100), move("ورق", 1150), move("قوطی (تولیدکننده بسیار طولانی)", 1300),
	}
	m := moveMessage(texts, moves, "fa")
	if m.Template != "price_alert_list" || len(m.Params) != 5 {
		t.Fatalf("3 biggest of 6: %s %v", m.Template, m.Params)
	}
	if m.Params[1].Value != "۶" || !strings.Contains(m.Body, "هشدار نوسان شدید") || !strings.Contains(m.Body, "فلز: آهن") {
		t.Fatalf("count and header: %v\n%s", m.Params, m.Body)
	}
	// Biggest first: قوطی +30 %, then تیرآهن −13.5 %, ورق +15 % … by size: 30, 15, 13.5 (the fourth, 12.5, is not named).
	if !strings.HasPrefix(m.Params[2].Value, "قوطی") || !strings.HasPrefix(m.Params[3].Value, "ورق") || !strings.HasPrefix(m.Params[4].Value, "تیرآهن") {
		t.Fatalf("order: %v", m.Params)
	}
	for _, p := range m.Params {
		if utf8.RuneCountInString(p.Value) > MaxParam {
			t.Fatalf("%s too long: %q", p.Name, p.Value)
		}
	}
	two := moveMessage(texts, moves[:2], "fa")
	if two.Template != "price_alert_list" || len(two.Params) != 5 || two.Params[4].Name != "LINE3" || two.Params[4].Value != "-" {
		t.Fatalf("two moves fill the third line with a dash: %s %v", two.Template, two.Params)
	}
	one := moveMessage(texts, moves[:1], "fa")
	if one.Template != "price_alert" {
		t.Fatalf("one product keeps the per-product SMS: %s", one.Template)
	}
}

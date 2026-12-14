package alerts

import (
	"strings"
	"testing"
	"unicode/utf8"
)

func TestProductParams(t *testing.T) {
	cases := []struct {
		name, tmpl string
		pieces     int
		dropped    string // what the SMS shows when even 4 pieces can't hold the whole name
	}{
		{"مس مفتول", "price_alert", 1, ""},
		{"شمش بلوم (150*150)5SP (فولاد خوزستان)", "price_alert_2", 2, ""},
		{"میلگرد آلیاژ CK45 (فولاد آلیاژی ایران)", "price_alert_2", 2, ""},
		{"شمش بلوم طول کوتاه (150*150)RST34-2 (صنایع فولاد آلیاژی پاسارگاد (مجتمع صنعتی ذوب آهن پاسارگاد))", "price_alert_4", 4, "شمش بلوم طول کوتاه (150*150)RST34-2 (صنایع فولاد آلیاژی پاسارگاد)"},
		{"ورق برنجی ضخامت 0.3 میلیمتر با ابعاد 660*2000 آلیاژ 70b به صورت شیت", "price_alert_4", 4, ""},
	}
	for _, c := range cases {
		tmpl, ps := ProductParams(c.name)
		if tmpl != c.tmpl || len(ps) != c.pieces {
			t.Errorf("%q: got %s with %d pieces: %v", c.name, tmpl, len(ps), ps)
			continue
		}
		var joined []string
		for _, p := range ps {
			if utf8.RuneCountInString(p.Value) > MaxParam {
				t.Errorf("%q: piece %q is longer than %d", c.name, p.Value, MaxParam)
			}
			joined = append(joined, p.Value)
		}
		want := c.name
		if c.dropped != "" {
			want = c.dropped
		}
		if got := strings.Join(joined, " "); got != want {
			t.Errorf("%q: pieces rejoin as %q (a name must stay complete)", c.name, got)
		}
	}
}

func TestProductParamsNeverCutsAWord(t *testing.T) {
	// One 40-letter word can't be split: the last resort is a «…» cut that still fits.
	tmpl, ps := ProductParams(strings.Repeat("ا", 40))
	if tmpl != "price_alert" || len(ps) != 1 || utf8.RuneCountInString(ps[0].Value) > MaxParam {
		t.Fatalf("%s %v", tmpl, ps)
	}
}

func TestFitParam(t *testing.T) {
	if got := FitParam("۱۱٬۰۳۷٬۶۷۰ تومان/کیلوگرم"); got != "۱۱٬۰۳۷٬۶۷۰ تومان/کیلوگرم" {
		t.Fatal(got)
	}
	if got := FitParam("۱٬۱۱۰٬۰۳۷٬۶۷۰ تومان/کیلوگرم"); got != "۱٬۱۱۰٬۰۳۷٬۶۷۰ تومان" {
		t.Fatalf("10-digit price loses its unit: %q", got)
	}
}

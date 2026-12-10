package api

import (
	"testing"
	"time"
)

func TestCallRange(t *testing.T) {
	d := func(s string) time.Time { v, _ := time.Parse(time.DateOnly, s); return v }
	cases := []struct {
		name, day string
		offset    int
		from, to  string
	}{
		{"saturday bought 15 days ago", "2026-12-12", -15, "2026-11-27", "2026-11-27"}, // 12 Dec 2026 is a Saturday
		{"thursday bought 15 days ago adds Friday's", "2026-12-10", -15, "2026-11-25", "2026-11-26"},
		{"thursday ending in 3 days adds Friday's", "2026-12-10", 3, "2026-12-13", "2026-12-14"},
		{"friday has its own plain list", "2026-12-11", -15, "2026-11-26", "2026-11-26"},
	}
	for _, c := range cases {
		from, to := callRange(d(c.day), c.offset)
		if from != d(c.from) || to != d(c.to) {
			t.Errorf("%s: got %s..%s, want %s..%s", c.name, from.Format(time.DateOnly), to.Format(time.DateOnly), c.from, c.to)
		}
	}
}

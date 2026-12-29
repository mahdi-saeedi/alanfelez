package prices

import (
	"testing"
	"time"
)

func TestPickMovers(t *testing.T) {
	today := time.Date(2026, 12, 29, 9, 0, 0, 0, time.UTC)
	yesterday := today.AddDate(0, 0, -1)
	rows := []Mover{
		{Index: 0, Market: "free", ObservedAt: today, PreviousAt: yesterday, BP: 100},
		{Index: 1, Market: "free", ObservedAt: today, PreviousAt: yesterday, BP: 300},
		{Index: 2, Market: "free", ObservedAt: today, PreviousAt: yesterday, BP: -200},
		{Index: 3, Market: "free", ObservedAt: yesterday, PreviousAt: yesterday.AddDate(0, 0, -1), BP: 900}, // not the latest day of its market
		{Index: 4, Market: "ime", ObservedAt: yesterday, PreviousAt: yesterday.AddDate(0, 0, -1), BP: -500}, // latest day of another market
		{Index: 5, Market: "free", ObservedAt: today, PreviousAt: today.AddDate(0, 0, -8), BP: 800},         // too old to compare
		{Index: 6, Market: "free", ObservedAt: today, PreviousAt: yesterday, BP: 0},
	}
	gainers, losers := PickMovers(rows, 3)
	check := func(name string, got []Mover, want ...int) {
		t.Helper()
		if len(got) != len(want) {
			t.Fatalf("%s: got %v, want indexes %v", name, got, want)
		}
		for i, m := range got {
			if m.Index != want[i] {
				t.Fatalf("%s: got %v, want indexes %v", name, got, want)
			}
		}
	}
	check("gainers", gainers, 1, 0)
	check("losers", losers, 4, 2)
}

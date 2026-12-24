package alerts

import (
	"os"
	"strings"
	"testing"
	"unicode/utf8"
)

// testdata/compact_names.tsv holds «metal, product name, short form» for every domestic product of 2026-12-24 (the list
// the owner reviewed). A change to the rule must show up there.
func TestCompactNameGolden(t *testing.T) {
	raw, err := os.ReadFile("testdata/compact_names.tsv")
	if err != nil {
		t.Fatal(err)
	}
	const room = 20 // MaxParam less « +۱۲٪»
	wrong := 0
	for _, line := range strings.Split(strings.TrimSpace(strings.ReplaceAll(string(raw), "\r", "")), "\n") {
		f := strings.Split(line, "\t")
		got := compactName(f[0], f[1], room)
		if utf8.RuneCountInString(got) > room || got == "" {
			t.Errorf("%q: %q is empty or too long", f[1], got)
		}
		if got != f[2] {
			if wrong++; wrong <= 15 {
				t.Errorf("%q: got %q, listed %q", f[1], got, f[2])
			}
		}
	}
	if wrong > 0 {
		t.Errorf("%d names differ from the list", wrong)
	}
}

func TestMoveLineFits(t *testing.T) {
	got := MoveLine("آلومینیوم", "شمش آلومینیوم 98% (آلومینیوم المهدی)", shortChange(-4520, "fa"))
	if utf8.RuneCountInString(got) > MaxParam || !strings.HasSuffix(got, "−۴۵٪") || strings.Contains(got, "…") {
		t.Fatal(got)
	}
	if shortChange(40000, "fa") != "+۴۰۰٪" || shortChange(1250, "en") != "+13%" {
		t.Fatal(shortChange(40000, "fa"), shortChange(1250, "en"))
	}
}

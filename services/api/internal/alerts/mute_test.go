package alerts

import (
	"testing"
	"time"

	"github.com/alanfelez/alanfelez/services/api/internal/prices"
)

func TestMoveMuted(t *testing.T) {
	today := time.Date(2026, 12, 19, 15, 0, 0, 0, prices.Tehran)
	tomorrow := time.Date(2026, 12, 20, 9, 0, 0, 0, prices.Tehran)
	early := time.Date(2026, 12, 20, 7, 0, 0, 0, prices.Tehran)
	if !moveMuted("zinc", today) || !moveMuted("zinc", early) || moveMuted("zinc", tomorrow) || !moveMuted("iron", today) || !moveMuted("iron", early) || moveMuted("copper", today) {
		t.Fatal("zinc entered today is muted; tomorrow's entries and other metals are not")
	}
}

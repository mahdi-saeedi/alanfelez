package alerts

import (
	"strings"
	"unicode/utf8"

	"github.com/alanfelez/alanfelez/services/api/internal/notify"
)

// MaxParam is the longest value sms.ir takes for one template parameter (its error: «طول رشته مقدار پارامتر، بیش از حد مجاز
// (25 کاراکتر) میباشد», status 114). A longer value makes sms.ir refuse the whole message.
const MaxParam = 25

// Templates for a product name that doesn't fit one parameter: the name is cut at word boundaries into 2 parameters
// (PRODUCT1, PRODUCT2), each up to MaxParam characters, so a name is never cut inside a word. The 4-piece template
// (price_alert_4) was deleted by the owner on 2026-12-22 to make room for the list template: a name that needs more than
// 2 pieces loses its trailing bracket parts first, and as a last resort its second piece ends with «…».
const (
	tmplAlert1 = "price_alert"   // PRODUCT PRICE CHANGE
	tmplAlert2 = "price_alert_2" // PRODUCT1 PRODUCT2 PRICE CHANGE
)

// ProductParams returns the sms.ir template and the product parameters for a product name: one parameter when the name
// fits, else 2 pieces split at word boundaries. A name that still can't be split to fit loses its trailing bracket
// parts first (the producer), and as a last resort is cut with «…».
func ProductParams(name string) (template string, params []notify.Param) {
	name = strings.Join(strings.Fields(name), " ")
	for _, candidate := range []string{name, withoutInnerBracket(name), withoutBrackets(name)} {
		if candidate == "" {
			continue
		}
		if utf8.RuneCountInString(candidate) <= MaxParam {
			return tmplAlert1, []notify.Param{{Name: "PRODUCT", Value: candidate}}
		}
		if parts := splitWords(candidate, 2); parts != nil {
			return tmplAlert2, []notify.Param{{Name: "PRODUCT1", Value: parts[0]}, {Name: "PRODUCT2", Value: parts[1]}}
		}
	}
	if parts := packTwo(withoutBrackets(name)); parts != nil {
		return tmplAlert2, []notify.Param{{Name: "PRODUCT1", Value: parts[0]}, {Name: "PRODUCT2", Value: parts[1]}}
	}
	return tmplAlert1, []notify.Param{{Name: "PRODUCT", Value: cut(name, MaxParam)}}
}

// packTwo is the last resort for a name too long for two pieces: whole words fill the first piece up to MaxParam, the rest
// goes to the second piece, cut with «…» if needed. nil when the name has no words or its first word alone is too long.
func packTwo(name string) []string {
	words := strings.Fields(name)
	first := 0
	for first < len(words) && utf8.RuneCountInString(strings.Join(words[:first+1], " ")) <= MaxParam {
		first++
	}
	if first == 0 || first == len(words) {
		return nil // nothing fits, or it fits one piece (handled before)
	}
	return []string{strings.Join(words[:first], " "), cut(strings.Join(words[first:], " "), MaxParam)}
}

// FitParam makes a parameter value fit MaxParam: a price loses its «/unit» first, anything else is cut with «…».
func FitParam(v string) string {
	if utf8.RuneCountInString(v) <= MaxParam {
		return v
	}
	if i := strings.LastIndex(v, "/"); i > 0 && utf8.RuneCountInString(v[:i]) <= MaxParam {
		return v[:i]
	}
	return cut(v, MaxParam)
}

// withoutInnerBracket drops the last bracket group nested inside another one (the producer's parent company):
// «A (B (C))» → «A (B)». A name with no nested brackets is returned empty (nothing to drop).
func withoutInnerBracket(name string) string {
	if !strings.HasSuffix(name, "))") {
		return ""
	}
	i := strings.LastIndex(name, "(")
	j := strings.Index(name[i:], ")")
	if i < 0 || j < 0 {
		return ""
	}
	return strings.ReplaceAll(strings.TrimSpace(name[:i]+name[i+j+1:]), " )", ")")
}

// withoutBrackets removes the bracket groups at the end of a name: «شمش بلوم (150*150)5SP (فولاد خوزستان)» → «شمش بلوم (150*150)5SP».
func withoutBrackets(name string) string {
	for strings.HasSuffix(name, ")") {
		depth, i := 0, len(name)-1
		for ; i >= 0; i-- {
			if name[i] == ')' {
				depth++
			} else if name[i] == '(' {
				depth--
				if depth == 0 {
					break
				}
			}
		}
		if i <= 0 {
			break
		}
		name = strings.TrimSpace(name[:i])
	}
	return name
}

// splitWords cuts s into exactly k groups of whole words, each at most MaxParam characters, with the longest group as
// short as possible; nil when there are fewer than k words or it can't be done.
func splitWords(s string, k int) []string {
	words := strings.Fields(s)
	n := len(words)
	if n < k {
		return nil
	}
	width := func(from, to int) int { return utf8.RuneCountInString(strings.Join(words[from:to], " ")) }
	const inf = 1 << 30
	// best[j][i]: the smallest longest-group width for the first i words in j groups; cut[j][i]: where the last group starts.
	best := make([][]int, k+1)
	cutAt := make([][]int, k+1)
	for j := range best {
		best[j], cutAt[j] = make([]int, n+1), make([]int, n+1)
		for i := range best[j] {
			best[j][i] = inf
		}
	}
	best[0][0] = 0
	for j := 1; j <= k; j++ {
		for i := j; i <= n; i++ {
			for m := j - 1; m < i; m++ {
				if best[j-1][m] == inf {
					continue
				}
				if v := max(best[j-1][m], width(m, i)); v < best[j][i] {
					best[j][i], cutAt[j][i] = v, m
				}
			}
		}
	}
	if best[k][n] > MaxParam {
		return nil
	}
	parts := make([]string, k)
	for j, i := k, n; j >= 1; j-- {
		m := cutAt[j][i]
		parts[j-1] = strings.Join(words[m:i], " ")
		i = m
	}
	return parts
}

func cut(s string, n int) string {
	r := []rune(s)
	if len(r) <= n {
		return s
	}
	return strings.TrimSpace(string(r[:n-1])) + "…"
}

// MoveLine is one line of the list SMS, «name change», within MaxParam: the name is shortened first (the producer in
// brackets, then cut with «…»), the change is never cut.
func MoveLine(name, change string) string {
	name = strings.Join(strings.Fields(name), " ")
	room := MaxParam - utf8.RuneCountInString(change) - 1
	for _, c := range []string{name, withoutInnerBracket(name), withoutBrackets(name)} {
		if c != "" && utf8.RuneCountInString(c) <= room {
			return c + " " + change
		}
	}
	return cut(withoutBrackets(name), room) + " " + change
}

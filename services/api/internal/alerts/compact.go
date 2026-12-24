package alerts

import (
	"regexp"
	"sort"
	"strings"
	"unicode/utf8"
)

// The list SMS has 25 characters for «name change», and cutting the end of a name lost exactly what tells two products
// apart (owner, 2026-12-24: two lines both read «شمش آلومینیوم 98…»). compactName says the same name in fewer letters
// instead: the metal's word goes (the SMS already says «فلز: …»), long words get short forms, and when that is not
// enough whole words are kept by how much they tell: product type, first size or code, brand or producer. A word is
// never cut in half. testdata/compact_names.tsv is the result for every domestic product name of 2026-12-24.

// metalWords is noise in a product name under «فلز: …». Iron is left alone («سنگ آهن», «آهن اسفنجی»).
var metalWords = map[string][]string{
	"آلومینیوم": {"آلومینیوم", "آلومینیومی"},
	"مس":        {"مس", "مسی"},
	"روی":       {"روی"},
	"سرب":       {"سرب", "سربی"},
	"برنج":      {"برنج", "برنجی"},
}

// shortForms are applied in order: the same meaning in fewer letters.
var shortForms = [][2]string{
	{"میلیمتر", "میل"}, {"میلی متر", "میل"}, {" درصد", "٪"}, {"با ضخامت", ""}, {"ضخامت", ""}, {"به صورت", ""},
	{"با ابعاد", ""}, {"ابعاد", ""}, {"با عیار", "عیار"}, {"با خلوص", ""}, {"خلوص", ""}, {"اینچ با ", "اینچ "},
	{"آلیاژ ", ""}, {"سایز", ""}, {"شمش بلوم", "بلوم"}, {"ورق گالوانیزه", "گالوانیزه"}, {"طول کوتاه", "کوتاه"},
	{"کنسانتره سنگ آهن", "کنسانتره"}, {"بنگاه تهران", "بنگاه"}, {"سنگ آهن", "سنگ\u200cآهن"},
}

// weakWords say little: kept only if there is room left.
var weakWords = wordSet("کارخانه فابریک شاخه متری اینچ شیت رول عرض استاندارد صنایع مجتمع شرکت گروه تولیدی بازرگانی صنعتی " +
	"فولاد آلومینیوم نورد و با در از تا میل عیار گسترش صنعت مهندسی روی مس")

// littleWords are never kept when a name has to be shortened: alone at the end they read as a broken sentence.
var littleWords = wordSet("و با در از عرض")

// notAProducer are words of a producer's name that don't tell one producer from another.
var notAProducer = wordSet("آهن ذوب ریخته گری معدنی توسعه پروفیل نوسازی")

var (
	aluminiumSheet  = regexp.MustCompile(`^ورق آلومینیوم .*?([0-9.]+) ?mm شیت ([0-9]+)\*([0-9]+)$`)
	spBeforeBracket = regexp.MustCompile(`\(([0-9]?SP)\(`) // «(5SP(150*150», written inside out in some names
	squareSection   = regexp.MustCompile(`([0-9]+)\*([0-9]+)`)
	sizeRange       = regexp.MustCompile(`([0-9۰-۹])تا([0-9۰-۹])`)
	steelGrade      = regexp.MustCompile(`-(A[1-4]|RST[0-9_]+|SAE[0-9]+|SWRH?[0-9A-Z]*)\b`)
	flatBar         = regexp.MustCompile(`([0-9]) عرض ([0-9])`)
	millimetres     = regexp.MustCompile(`([0-9])mm\b`)
	letterDigit     = regexp.MustCompile(`([آ-ی])([0-9۰-۹])`)
	branchLength    = regexp.MustCompile(`(?:شاخه )?([0-9]+) متری`)
	hasDigit        = regexp.MustCompile(`[0-9۰-۹]`)
	hasDigitOrLatin = regexp.MustCompile(`[0-9۰-۹A-Za-z]`)
)

func wordSet(s string) map[string]bool {
	m := map[string]bool{}
	for _, w := range strings.Fields(s) {
		m[w] = true
	}
	return m
}

// compactName is name within room characters (see the comment above). metal is the metal's Persian name.
func compactName(metal, name string, room int) string {
	s := strings.Join(strings.Fields(name), " ")
	if utf8.RuneCountInString(s) <= room {
		return s
	}
	s = spBeforeBracket.ReplaceAllString(s, "($1 (")
	// An aluminium sheet is told apart by thickness and size: «ورق 0.5*1000*2000» (owner, 2026-12-24).
	if m := aluminiumSheet.FindStringSubmatch(s); m != nil {
		if out := "ورق " + m[1] + "*" + m[2] + "*" + m[3]; utf8.RuneCountInString(out) <= room {
			return out
		}
	}
	// Oxide and sulfide ores are different products, so that word stays, and the metal's with it (owner, 2026-12-24).
	ore := (strings.HasPrefix(s, "کنسانتره ") || strings.HasPrefix(s, "کلوخه ")) && (strings.Contains(s, "سولفیدی") || strings.Contains(s, "اکسیدی"))
	if ore {
		s = strings.NewReplacer("کنسانتره ", "کنس. ", "سولفیدی", "سولف.", "اکسیدی", "اکسید.").Replace(s)
	}
	for _, r := range shortForms {
		s = strings.ReplaceAll(s, r[0], r[1])
	}
	s = squareSection.ReplaceAllStringFunc(s, func(v string) string { // a square section: 150*150 is 150
		if a, b, _ := strings.Cut(v, "*"); a == b {
			return a
		}
		return v
	})
	s = sizeRange.ReplaceAllString(s, "$1-$2")
	s = steelGrade.ReplaceAllString(s, " $1") // the grade is its own word, so it can give way
	s = flatBar.ReplaceAllString(s, "$1*$2")  // flat bar: thickness*width
	s = millimetres.ReplaceAllString(s, "$1")
	s = letterDigit.ReplaceAllString(s, "$1 $2")
	s = branchLength.ReplaceAllString(s, "${1}متری")

	brackets := strings.NewReplacer("(", " ", ")", " ")
	// The producer's own word (not «فولاد», «صنایع»…) tells two products of one size apart.
	own := ""
	producer := map[string]bool{} // its filler words («صنعت», «فولاد») are never kept
	if i := strings.Index(s, "("); i >= 0 {
		for _, w := range strings.Fields(brackets.Replace(s[i:])) {
			producer[w] = true
			if own == "" && !weakWords[w] && !notAProducer[w] && !hasDigitOrLatin.MatchString(w) {
				own = w
			}
		}
	}
	words := strings.Fields(brackets.Replace(s))
	var kept []string
	for _, w := range words {
		noise := false
		for _, m := range metalWords[metal] {
			noise = noise || (w == m && !ore)
		}
		if !noise {
			kept = append(kept, w)
		}
	}
	if len(kept) > 0 {
		words = kept
	}
	if j := strings.Join(words, " "); utf8.RuneCountInString(j) <= room {
		return j
	}

	firstSize := 0
	for i := 1; i < len(words); i++ {
		if hasDigit.MatchString(words[i]) {
			firstSize = i
			break
		}
	}
	rank := func(i int) float64 {
		w := words[i]
		switch {
		case i == 0:
			return 0 // the product type
		case strings.HasSuffix(w, "متری"):
			return 4
		case w == own:
			return 2.5
		case hasDigit.MatchString(w):
			if i == firstSize {
				return 0.5 // the first size matters more than the brand
			}
			return 2.7 // further sizes, grades, lengths
		case weakWords[w]:
			return 5
		case i == 1:
			return 1 // «شمش بلوم», «کابل افشان», «ورق سیاه»
		}
		return 3 // brand, producer, city
	}
	order := make([]int, 0, len(words))
	for i, w := range words {
		if !littleWords[w] && (!weakWords[w] || !producer[w]) {
			order = append(order, i)
		}
	}
	sort.SliceStable(order, func(a, b int) bool { return rank(order[a]) < rank(order[b]) })
	keep := make([]bool, len(words))
	pick := func(extra int) string {
		var out []string
		for i, w := range words {
			if keep[i] || i == extra {
				out = append(out, w)
			}
		}
		return strings.Join(out, " ")
	}
	for _, i := range order {
		if utf8.RuneCountInString(pick(i)) <= room {
			keep[i] = true
		}
	}
	if out := pick(-1); out != "" {
		return out
	}
	return cut(words[0], room)
}

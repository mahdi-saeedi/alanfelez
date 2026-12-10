package xlsx

import (
	"archive/zip"
	"bytes"
	"encoding/xml"
	"io"
	"strings"
	"testing"
)

func TestWriteIsWellFormed(t *testing.T) {
	data, err := Write([]Sheet{
		{Name: "خلاصه / Summary: 1", Rows: [][]any{{"نام", "مبلغ"}, {"علی <&>", int64(2500000)}, {"x", 1.5}}, Wide: []int{20, 12}},
		{Name: "", Rows: [][]any{{"a"}}},
	}, true)
	if err != nil {
		t.Fatal(err)
	}
	z, err := zip.NewReader(bytes.NewReader(data), int64(len(data)))
	if err != nil {
		t.Fatal(err)
	}
	seen := map[string]string{}
	for _, f := range z.File {
		r, _ := f.Open()
		b, _ := io.ReadAll(r)
		_ = r.Close()
		if err := xml.Unmarshal(b, new(struct{ XMLName xml.Name })); err != nil {
			t.Fatalf("%s is not well-formed XML: %v", f.Name, err)
		}
		seen[f.Name] = string(b)
	}
	for _, name := range []string{"[Content_Types].xml", "_rels/.rels", "xl/workbook.xml", "xl/_rels/workbook.xml.rels", "xl/styles.xml", "xl/worksheets/sheet1.xml", "xl/worksheets/sheet2.xml"} {
		if _, ok := seen[name]; !ok {
			t.Errorf("missing %s", name)
		}
	}
	if !strings.Contains(seen["xl/worksheets/sheet1.xml"], "علی &lt;&amp;&gt;") || !strings.Contains(seen["xl/worksheets/sheet1.xml"], `rightToLeft="1"`) {
		t.Error("text is not escaped or the sheet is not right-to-left")
	}
	if !strings.Contains(seen["xl/workbook.xml"], `name="Sheet2"`) || strings.Contains(seen["xl/workbook.xml"], "/") && strings.Contains(seen["xl/workbook.xml"], `name="خلاصه /`) {
		t.Errorf("sheet names: %s", seen["xl/workbook.xml"])
	}
	if got := colName(27); got != "AB" {
		t.Errorf("colName(27) = %s", got)
	}
}

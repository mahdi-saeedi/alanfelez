import "server-only";
import path from "node:path";
import React from "react";
import { Document, Font, Image, Page, renderToBuffer, StyleSheet, Text, View } from "@react-pdf/renderer";
import { exportAsset, type ExportData } from "./export-data";

const FONTS = path.join(process.cwd(), "public", "export-assets", "fonts");
Font.register({ family: "Vazirmatn", fonts: [{ src: path.join(FONTS, "Vazirmatn-Regular.ttf") }, { src: path.join(FONTS, "Vazirmatn-Bold.ttf"), fontWeight: 700 }] });
Font.registerHyphenationCallback((w) => [w]); // never break a word

const s = StyleSheet.create({
  page: { fontFamily: "Vazirmatn", fontSize: 10, padding: 30, paddingBottom: 46, color: "#1c2331" },
  mark: { position: "absolute", top: 150, left: 190, width: 460, height: 460, opacity: 0.09, transform: "rotate(-28deg)" },
  head: { alignItems: "center", marginBottom: 14 },
  logo: { width: 46, height: 46 },
  headText: { marginHorizontal: 10 },
  brand: { fontSize: 16, fontWeight: 700 },
  contact: { fontSize: 9, color: "#4b5563", marginTop: 2 },
  title: { fontSize: 15, fontWeight: 700, marginTop: 4 },
  sub: { fontSize: 9, color: "#6b7280", marginTop: 2, marginBottom: 8 },
  tr: { paddingVertical: 5, paddingHorizontal: 4, borderBottomWidth: 0.5, borderBottomColor: "#c8c8c4" },
  th: { backgroundColor: "#1c2331", color: "#ffffff", fontWeight: 700, paddingVertical: 5, paddingHorizontal: 4 },
  note: { marginTop: 12, fontSize: 8, color: "#6b7280" },
  foot: { position: "absolute", bottom: 20, left: 30, right: 30, flexDirection: "row", justifyContent: "space-between", fontSize: 8, color: "#6b7280" },
});

const FLEX = [3.2, 1.6, 1.5, 1.3, 1.1, 1.8, 2];

/** The PDF: A4 landscape, the brand block, the table, the estimates note, and the faded logo behind every page. */
export async function buildPdf(d: ExportData): Promise<Buffer> {
  const logo = await exportAsset("logo.png");
  const dir = d.rtl ? "row-reverse" : "row";
  const align = d.rtl ? "right" : "left";
  const cols = [d.t.colProduct, d.t.colMarket, d.t.colPrice, d.t.colUnit, d.t.colChange, d.t.colSource, d.t.colUpdated];
  const line = (cells: string[], style: React.ComponentProps<typeof View>["style"], key: string | number) => (
    <View key={key} style={[{ flexDirection: dir }, style]} wrap={false}>
      {cells.map((c, i) => <Text key={i} style={{ flex: FLEX[i], textAlign: align, paddingHorizontal: 3 }}>{c}</Text>)}
    </View>
  );
  const doc = (
    <Document title={d.title} author={d.brand.en} creator={d.brand.en} producer={d.brand.en}>
      <Page size="A4" orientation="landscape" style={s.page}>
        <Image src={logo} fixed style={s.mark} />
        <View style={[s.head, { flexDirection: dir }]}>
          <Image src={logo} style={s.logo} />
          <View style={s.headText}>
            <Text style={[s.brand, { textAlign: align }]}>{d.brand.fa} · {d.brand.en}</Text>
            <Text style={[s.contact, { textAlign: align }]}>{[d.site, ...d.phones.map((p) => `${d.t.phone}: ${p}`), d.email].filter(Boolean).join("   |   ")}</Text>
          </View>
        </View>
        <Text style={[s.title, { textAlign: align }]}>{d.title}</Text>
        <Text style={[s.sub, { textAlign: align }]}>{d.subtitle} · {d.generated}</Text>
        {line(cols, s.th, "h")}
        {d.rows.length ? d.rows.map((r, i) => line([r.product, r.market, r.price, r.unit, r.change, r.source, r.updated], s.tr, i)) : <Text style={{ textAlign: align, marginTop: 8 }}>{d.t.none}</Text>}
        <Text style={[s.note, { textAlign: align }]}>{d.t.note}</Text>
        <View style={[s.foot, { flexDirection: dir }]} fixed>
          <Text>{d.brand.en} · {d.site}</Text>
          <Text render={({ pageNumber, totalPages }) => d.t.page(pageNumber, totalPages)} />
        </View>
      </Page>
    </Document>
  );
  return renderToBuffer(doc);
}

import "server-only";
import ExcelJS from "exceljs";
import { exportAsset, type ExportData } from "./export-data";

/** The Excel file: the brand block on top (logo, name, site, phone), the prices as real numbers, the faded logo as the sheet background. */
export async function buildXlsx(d: ExportData): Promise<Buffer> {
  const wb = new ExcelJS.Workbook();
  wb.creator = d.brand.en;
  wb.created = new Date();
  const ws = wb.addWorksheet(d.t.sheet.slice(0, 31), { views: [{ rightToLeft: d.rtl, state: "frozen", ySplit: 6 }], pageSetup: { orientation: "landscape", fitToPage: true, fitToWidth: 1, fitToHeight: 0 } });
  const logo = wb.addImage({ buffer: (await exportAsset("logo.png")) as never, extension: "png" });
  const tile = wb.addImage({ buffer: (await exportAsset("watermark.png")) as never, extension: "png" });
  ws.addBackgroundImage(tile);
  const cols = [d.t.colProduct, d.t.colMarket, d.t.colPrice, d.t.colUnit, d.t.colChange, d.t.colSource, d.t.colUpdated];
  ws.columns = [{ width: 44 }, { width: 18 }, { width: 16 }, { width: 14 }, { width: 14 }, { width: 28 }, { width: 22 }];
  ws.addImage(logo, { tl: { col: 0, row: 0 }, ext: { width: 56, height: 56 } });
  ws.mergeCells("B1:G1");
  ws.getCell("B1").value = `${d.brand.fa} · ${d.brand.en}`;
  ws.getCell("B1").font = { bold: true, size: 16, color: { argb: "FF1C2331" } };
  ws.mergeCells("B2:G2");
  ws.getCell("B2").value = [d.site, ...d.phones.map((p) => `${d.t.phone}: ${p}`), d.email].filter(Boolean).join("   |   ");
  ws.getCell("B2").font = { size: 11, color: { argb: "FF4B5563" } };
  ws.mergeCells("A4:G4");
  ws.getCell("A4").value = d.title;
  ws.getCell("A4").font = { bold: true, size: 14 };
  ws.mergeCells("A5:G5");
  ws.getCell("A5").value = `${d.subtitle} · ${d.generated}`;
  ws.getCell("A5").font = { size: 10, color: { argb: "FF6B7280" } };
  ws.getRow(1).height = 24;
  ws.getRow(2).height = 22;
  const head = ws.getRow(6);
  head.values = cols;
  head.eachCell((c) => {
    c.font = { bold: true, color: { argb: "FFFFFFFF" } };
    c.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF1C2331" } };
    c.alignment = { horizontal: d.rtl ? "right" : "left", vertical: "middle" };
  });
  for (const r of d.rows) {
    const row = ws.addRow([r.product, r.market, r.amount, r.unit, r.change, r.source, r.updated]);
    row.getCell(3).numFmt = "#,##0";
    row.getCell(3).alignment = { horizontal: "right" };
    row.eachCell((c) => { c.border = { bottom: { style: "hair", color: { argb: "FFC8C8C4" } } }; });
  }
  if (!d.rows.length) ws.addRow([d.t.none]);
  const note = ws.addRow([]);
  ws.mergeCells(`A${note.number + 1}:G${note.number + 1}`);
  const c = ws.getCell(`A${note.number + 1}`);
  c.value = d.t.note;
  c.font = { size: 9, color: { argb: "FF6B7280" } };
  c.alignment = { wrapText: true, vertical: "top" };
  ws.getRow(note.number + 1).height = 30;
  ws.headerFooter.oddFooter = `&C${d.brand.en} · ${d.site}`;
  return Buffer.from(await wb.xlsx.writeBuffer());
}

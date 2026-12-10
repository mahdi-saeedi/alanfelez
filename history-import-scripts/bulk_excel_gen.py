"""
The daily price files for the admin's bulk upload (one Excel file per metal), in the order of the site.

Usage: python bulk_excel_gen.py <database> <out dir>      (reads market.* with docker exec alanfelez-postgres-1 psql)
The same ordering is in apps/admin/src/pages/bulk-csv.ts (siteOrder) and the same columns as the admin's own download
(HEADER there); the upload finds «series» and «قیمت جدید» by their titles. Needs openpyxl.
"""
import json, subprocess, sys, datetime, zoneinfo
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

DB, OUT = sys.argv[1], sys.argv[2]
METALS = ["aluminum", "copper", "zinc", "lead", "brass", "cast-iron", "iron"]  # METAL_ORDER in bulk-csv.ts
HEADER = ["series", "فلز", "دسته", "گروه", "محصول", "بازار", "واحد", "قیمت فعلی", "تاریخ قیمت فعلی", "قیمت جدید"]
CAT = {"raw": "مواد معدنی", "intermediate": "محصولات میانی", "scrap": "ضایعات"}
MARKET = {"ime": "بورس کالای ایران", "free": "بازار", "global": "قیمت جهانی"}
UNIT = {"USD": "دلار/تن", "ton": "تومان/تن", "bar": "تومان/شاخه", "meter": "تومان/متر"}

SQL = """
select coalesce(json_agg(r), '[]') from (
 select s.slug, s.currency, s.unit, s.sort as "seriesSort", p.name_fa as "productFa",
        m.slug as metal, m.name_fa as "metalFa", c.slug as category, c.sort as "categorySort",
        mk.slug as market, g.name_fa as "group", g.sort as "groupSort",
        l.price_minor as latest, l.observed_at as "latestAt"
 from market.price_series s
 join market.products p on p.id = s.product_id
 join market.metals m on m.id = p.metal_id
 join market.product_categories c on c.id = p.category_id
 join market.markets mk on mk.id = s.market_id
 left join market.product_groups g on g.id = p.group_id
 left join market.price_latest l on l.series_id = s.id
 where s.active
) r
"""

def query():
    out = subprocess.run(["docker", "exec", "alanfelez-postgres-1", "psql", "-U", "alanfelez", "-d", DB, "-At", "-c", SQL],
                         capture_output=True, text=True, encoding="utf-8", check=True).stdout
    return json.loads(out)

def jalali(d):  # Gregorian date -> (jy, jm, jd)
    gy, gm, gd = d.year - 1600, d.month - 1, d.day - 1
    gdm = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    gn = 365 * gy + (gy + 3) // 4 - (gy + 99) // 100 + (gy + 399) // 400
    for i in range(gm): gn += gdm[i]
    if gm > 1 and ((d.year % 4 == 0 and d.year % 100 != 0) or d.year % 400 == 0): gn += 1
    gn += gd
    jn = gn - 79
    jnp = jn // 12053; jn %= 12053
    jy = 979 + 33 * jnp + 4 * (jn // 1461); jn %= 1461
    if jn >= 366: jy += (jn - 1) // 365; jn = (jn - 1) % 365
    jdm = [31] * 6 + [30] * 5 + [29]
    i = 0
    while i < 11 and jn >= jdm[i]: jn -= jdm[i]; i += 1
    return jy, i + 1, jn + 1

def order_key(r):
    mr = METALS.index(r["metal"]) if r["metal"] in METALS else len(METALS)
    return (mr, r["metal"], 0 if r["market"] == "global" else 1, r["categorySort"], 0 if r["market"] == "ime" else 1,
            r["groupSort"] if r["groupSort"] is not None else 2**53, r["group"] or "", r["seriesSort"], r["slug"])

def price(r):
    if r["latest"] is None: return None
    v = int(r["latest"])
    if r["currency"] == "USD":
        return v // 100 if v % 100 == 0 else v / 100
    return v // 10

def main():
    rows = sorted(query(), key=order_key)
    json.dump(rows, open(OUT + "/_order.json", "w", encoding="utf-8"), ensure_ascii=False)
    tz = zoneinfo.ZoneInfo("Asia/Tehran")
    n = 0
    for i, metal in enumerate(METALS, 1):
        mine = [r for r in rows if r["metal"] == metal]
        if not mine: continue
        wb = openpyxl.Workbook(); ws = wb.active; ws.title = "prices"; ws.sheet_view.rightToLeft = True
        ws.append(HEADER)
        for r in mine:
            when = None
            if r["latestAt"]:
                d = datetime.datetime.fromisoformat(r["latestAt"].replace("Z", "+00:00")).astimezone(tz)
                when = "%04d/%02d/%02d" % jalali(d.date())
            ws.append([r["slug"], r["metalFa"], CAT.get(r["category"], r["category"]), r["group"] or "", r["productFa"],
                       MARKET.get(r["market"], r["market"]), UNIT["USD"] if r["currency"] == "USD" else UNIT.get(r["unit"], "تومان/کیلوگرم"),
                       price(r), when, None])
        for c in ws[1]:
            c.font = Font(bold=True, color="FFFFFF"); c.fill = PatternFill("solid", fgColor="2B2B2B"); c.alignment = Alignment(horizontal="center")
        ws["J1"].fill = PatternFill("solid", fgColor="B8860B")
        new = PatternFill("solid", fgColor="FFF4CC")
        for row in ws.iter_rows(min_row=2):
            row[7].number_format = "#,##0.##"
            row[9].fill = new
        for col, w in zip("ABCDEFGHIJ", [30, 10, 16, 26, 56, 18, 14, 16, 16, 16]):
            ws.column_dimensions[col].width = w
        ws.freeze_panes = "E2"
        ws.auto_filter.ref = "A1:J%d" % ws.max_row
        help_ = wb.create_sheet("راهنما")
        help_.sheet_view.rightToLeft = True
        for line in ["فقط ستون «قیمت جدید» را پر کنید (قیمت به واحد ستون «واحد»: تومان برای هر کیلوگرم/تن/شاخه/متر، دلار برای هر تن).",
                     "ردیفی که قیمت جدید ندارد، با همان قیمت قبلی برای امروز ثبت می‌شود (بدون تغییر).",
                     "ستون‌ها را جابه‌جا یا ردیف‌ها را مرتب نکنید؛ ستون «series» و «قیمت جدید» با عنوانشان خوانده می‌شوند.",
                     "ردیف‌ها به ترتیب سایت‌اند: قیمت جهانی، مواد معدنی، محصولات میانی، ضایعات."]:
            help_.append([line])
        help_.column_dimensions["A"].width = 120
        wb.save("%s/%d-%s.xlsx" % (OUT, i, metal)); n += len(mine)
        print(metal, len(mine))
    print("rows", n)
main()

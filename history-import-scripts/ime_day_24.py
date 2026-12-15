"""IME trades of 21 and 22 Azar 1405 from the owner's four export files (tableExport (13..16).csv: iron/steel, aluminium, copper, iron ore).
Price of a symbol and day = sum of the trade values / sum of the volumes of its priced contracts (Rial per kg; value is in thousand Rial,
volume in tons), rows with no trade are skipped. Prints what exists on the site (local DB) and what is new; writes ime_days.json."""
import csv, json, re, collections, subprocess, sys
D = "C:/Users/MOHAMAD/Desktop/"
FILES = [("iron", "tableExport (17).csv"), ("aluminum", "tableExport (18).csv"), ("copper", "tableExport (19).csv"), ("iron", "tableExport (20).csv")]
DAY = {"1405/09/24": "2026-12-15"}
num = lambda s: float(s.replace(",", "") or 0)
def series_slug(metal, sym):
    b = sym.strip().lower()
    if metal != "iron": b = re.sub(r"-00$", "", b)
    return f"{metal}-ime-" + re.sub(r"[^a-z0-9-]", "-", b) + "-ime"
acc = collections.defaultdict(lambda: [0.0, 0.0])
info = {}
for metal, f in FILES:
    for r in list(csv.reader(open(D + f, encoding="utf-8-sig")))[1:]:
        if len(r) < 15 or not r[5].strip() or num(r[12]) <= 0 or num(r[6]) <= 0: continue
        d = DAY[r[14].strip()]
        s = series_slug(metal, r[1])
        a = acc[(s, d)]; a[0] += num(r[6]); a[1] += num(r[12])
        info[s] = (metal, r[1].strip(), r[0].strip(), r[3].strip())
days = {k: int(round(v / vol)) for k, (v, vol) in acc.items()}
out = subprocess.run(["docker", "exec", "alanfelez-postgres-1", "psql", "-U", "alanfelez", "-d", "alanfelez", "-At", "-c", "select slug||'|'||active from market.price_series where slug like '%-ime'"], capture_output=True, text=True, encoding="utf-8").stdout.split()
have = dict(x.split("|") for x in out)
rows = sorted((s, d, p) for (s, d), p in days.items())
new = sorted({s for s, _, _ in rows if s not in have})
inactive = sorted({s for s, _, _ in rows if have.get(s) == "f"})
print(len(rows), "prices,", len({s for s, _, _ in rows}), "symbols;", len(new), "new:", new, ";", len(inactive), "hidden on the site:", inactive)
json.dump({"rows": rows, "info": info, "new": new}, open("ime_days_24.json", "w", encoding="utf-8"), ensure_ascii=False)

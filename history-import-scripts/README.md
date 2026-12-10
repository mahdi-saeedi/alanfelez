# Scripts that generated the price-history migrations (kept for the next developer; NOT part of the build)

All have hard-coded Windows paths of Claude's temporary scratchpad (variables `S`, `OLD`, `BASE`, `M`): change them before use.
They read the client's files (Word posts / IME CSV exports), compute prices and WRITE a goose migration into
services/api/migrations/. The migrations themselves are the source of truth: read them first.

| script | what |
|---|---|
| an8.py | `j2g(jy,jm,jd)` Jalali -> Gregorian (test: 1405/09/01 = 2026-11-22); a first parser of the Hoveida channel file |
| gen84.py | 00084: tin replaced, heavy iron for both, small cast iron (shows "clean() then compare with loaded" pattern) |
| gapfill.py | 00085: holes > 30 days filled from the steadiest product of the same metal (ratio of the days around the hole) |
| gen87.py | 00087: ratio-based completion of thin series (local ratio over 45 days) |
| spikes4.py, w90.py | 00090: largest consistent chain per series (jump limit 10 %, main source weight 4), estimate by ratio, write the VALUES |
| ime_gen.py, ime_sql.py | 00094/00095: IME products and history from the 7 non-steel export files |
| steel_gen.py, steel_sql.py | 00096-00098: iron IME products and history from the 11 steel files |
| en_names.py | 00100/00101: English names of the IME products (word dictionary; 00101 holds the hand fixes) |

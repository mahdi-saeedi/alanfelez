import csv,collections,json,re
OLD="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/fc7903c505872b08/f5553b6a-927d-4948-95ab-397bb3dd5987/scratchpad/"
BASE="C:/Users/MOHAMAD/Desktop/تاریخچه قیمتی/بورس کالا/"
exec(open(OLD+'an8.py',encoding='utf8').read().split("rows=json.load")[0])   # j2g
pairs=json.load(open(OLD+'imeall.json')); site=set(pairs)
num=lambda s:float(s.replace(',','') or 0)
def slugof(sym): return 'iron-ime-'+re.sub(r'[^a-z0-9-]','-',sym.strip().lower())
def fix(n): return re.sub(r'\s+',' ',n.replace('\u200c',' ')).strip()
def group(name):
    n=fix(name)
    if n.startswith('شمش بلوم') or n.startswith('شمش'): return 'شمش بلوم بورس کالا','IME bloom',15
    if n.startswith('تختال'): return 'تختال بورس کالا','IME slab',19
    if n.startswith('تیرآهن') or n.startswith('تیر آهن'): return 'تیرآهن بورس کالا','IME beam',16
    if n.startswith('نبشی'): return 'نبشی بورس کالا','IME angle',17
    if n.startswith('ناودانی'): return 'ناودانی بورس کالا','IME channel',18
    if n.startswith('ورق'): return 'ورق بورس کالا','IME sheet and plate',14
    if 'میلگرد' in n or n.startswith('سبد') or 'کلاف' in n: return 'میلگرد بورس کالا','IME rebar and bar',13
    return None
syms={}
for i in range(1,12):
    rows=list(csv.reader(open(BASE+f'بورس کالا فولاد {i}.csv',encoding='utf-8-sig')))[1:]
    for r in rows:
        if len(r)<15 or not r[5].strip() or num(r[12])<=0 or num(r[6])<=0: continue
        y,m,d=map(int,r[14].split('/')); g=str(j2g(y,m,d))
        s=syms.setdefault(r[1].strip(),{'days':collections.defaultdict(lambda:[0.0,0.0]),'rows':[]})
        a=s['days'][g]; a[0]+=num(r[6]); a[1]+=num(r[12])
        s['rows'].append((g,r[0].strip(),r[3].strip()))
out=[]
for sym,s in syms.items():
    s['rows'].sort(); g,name,prod=s['rows'][-1]
    days={d:int(round(v/vol)) for d,(v,vol) in s['days'].items() if vol>0}
    slug=slugof(sym)
    out.append({'sym':sym,'slug':slug,'name':fix(name),'prod':prod,'exists':slug in site,'group':group(name),'days':days,'first':min(days),'last':max(days)})
json.dump(out,open(S+'steel_syms.json','w'),ensure_ascii=False)
print(len(out),'symbols with priced trades;',sum(1 for o in out if o['exists']),'already on the site;',sum(len(o['days']) for o in out),'prices')
nog=[o for o in out if o['group'] is None]; print('without a box:',len(nog),collections.Counter(o['name'] for o in nog).most_common(25))
dup=collections.Counter(o['slug'] for o in out); print('dup slugs',[k for k,v in dup.items() if v>1][:5])
print(collections.Counter((o['group'][0] if o['group'] else None,o['exists']) for o in out))
print('site iron IME not in files:',len([s for s in site if s.startswith('iron-ime-') and s not in {o['slug'] for o in out}]))
print('new, last trade before 2025-12-01:',sum(1 for o in out if not o['exists'] and o['last']<'2025-12-01'))

import csv,collections,json,re,datetime
OLD="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/fc7903c505872b08/f5553b6a-927d-4948-95ab-397bb3dd5987/scratchpad/"
BASE="C:/Users/MOHAMAD/Desktop/تاریخچه قیمتی/بورس کالا/"
exec(open(OLD+'an8.py',encoding='utf8').read().split("rows=json.load")[0])   # j2g
FILES=[('aluminum','بورس کالا آلومینیوم.csv'),('zinc','بورس کالا روی.csv'),('zinc','بورس کالا ماده معدنی روی.csv'),('lead','بورس کالا سرب.csv'),('copper','بورس کالا مس.csv'),('cast-iron','بورس کالا چدن.csv'),('iron','بورس کالای اهن اسفنجی.csv')]
pairs=json.load(open(OLD+'imeall.json'))
site=set(pairs)
PFX={'aluminum':'aluminum-ime-','zinc':'zinc-ime-','lead':'lead-ime-','copper':'copper-ime-','cast-iron':'cast-iron-ime-','iron':'iron-ime-'}
num=lambda s:float(s.replace(',','') or 0)
def slugof(metal,sym):
    b=sym.strip().lower()
    if metal!='iron': b=re.sub(r'-00$','',b)
    return PFX[metal]+re.sub(r'[^a-z0-9-]','-',b)
def group(metal,name):
    if metal=='aluminum':
        if 'هیدروکسید' in name or 'اکسید' in name: return 'اکسید و هیدروکسید آلومینیوم بورس کالا','IME aluminum oxide and hydroxide',22
        if name.startswith('شمش آلیاژ'): return 'آلیاژ آلومینیوم بورس کالا','IME aluminum alloy',19
        if name.startswith('بیلت') or name.startswith('مفتول'): return 'بیلت و مفتول بورس کالا','IME billet and wire rod',20
        return 'شمش آلومینیوم بورس کالا','IME aluminum ingot',18
    if metal=='zinc':
        if name.startswith('خاک روی'): return 'خاک روی بورس کالا','IME zinc ore (calamine)',19
        return 'شمش روی بورس کالا','IME zinc ingot',18
    if metal=='lead': return 'شمش سرب بورس کالا','IME lead ingot',18
    if metal=='cast-iron': return 'شمش چدن بورس کالا','IME cast iron ingot',18
    if metal=='iron': return 'آهن اسفنجی بورس کالا','IME sponge iron (DRI)',22
    if metal=='copper':
        if name.startswith('مس کاتد'): return 'مس کاتد بورس کالا','IME copper cathode',17
        if name.startswith('مس کم عیار'): return 'سرباره مس بورس کالا','IME copper slag',21
        if name.startswith('اسلب') or name.startswith('بیلت'): return 'اسلب و بیلت مسی بورس کالا','IME copper slab and billet',20
        if name.startswith('سیم و مفتول'): return 'سیم و مفتول مسی بورس کالا','IME copper wire and rod',19
        return 'مس مفتول بورس کالا','IME copper wire rod',18
syms={}
for metal,f in FILES:
    rows=list(csv.reader(open(BASE+f,encoding='utf-8-sig')))[1:]
    for r in rows:
        if not r[5].strip() or num(r[12])<=0 or num(r[6])<=0: continue
        y,m,d=map(int,r[14].split('/')); g=str(j2g(y,m,d))
        key=(metal,r[1].strip())
        s=syms.setdefault(key,{'days':collections.defaultdict(lambda:[0.0,0.0]),'rows':[]})
        a=s['days'][g]; a[0]+=num(r[6]); a[1]+=num(r[12])
        s['rows'].append((g,r[0].strip(),r[3].strip()))
out=[]
for (metal,sym),s in syms.items():
    s['rows'].sort()
    g,name,prod=s['rows'][-1]
    days={d:int(round(v/vol)) for d,(v,vol) in s['days'].items() if vol>0}
    slug=slugof(metal,sym)
    grp=group(metal,name)
    out.append({'metal':metal,'sym':sym,'slug':slug,'name':name,'prod':prod,'exists':slug in site,'group':grp,'days':days,'first':min(days),'last':max(days)})
json.dump(out,open(S+'ime_syms.json','w'),ensure_ascii=False)
import collections as C
print(len(out),'symbols;',sum(1 for o in out if o['exists']),'already on the site;',sum(len(o['days']) for o in out),'prices')
print(C.Counter((o['metal'],o['group'][0],o['exists']) for o in out))
dup=C.Counter(o['slug'] for o in out); print('duplicate slugs',[k for k,v in dup.items() if v>1])
stale=[o for o in out if o['last']<'2025-12-01' and not o['exists']]; print('new but not traded since 2025-12-01:',len(stale))

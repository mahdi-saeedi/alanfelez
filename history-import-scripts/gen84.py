import re,json,glob,collections,statistics as st,datetime
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
D=datetime.date.fromisoformat
def shift(x,o): return str(D(x)+datetime.timedelta(days=o))
L=collections.defaultdict(dict)
for f in sorted(glob.glob('services/api/migrations/00*_*.sql')):
    n=int(f.replace(chr(92),'/').split('/')[-1][:5])
    if n>=84: continue
    for m in re.finditer(r"\('([a-z0-9-]+-free)',\s*'(\d{4}-\d\d-\d\d)',\s*(\d+)\)",open(f,encoding='utf8').read()):
        L[m.group(1)].setdefault(m.group(2),int(m.group(3)))
i11=json.load(open(S+'i11.json')); c10=json.load(open(S+'c10.json'))
SRC={'11':i11,'10':{'heavy1':c10['heavy'],'heavy_cut':c10['heavy_cut'],'cast_fine':c10['cast_fine'],'cast':c10['cast']}}

def clean(v):
    ds=sorted(v); out={}; fixed=[]; dropped=[]
    for i,x in enumerate(ds):
        nb=[v[ds[j]] for j in list(range(max(0,i-3),i))+list(range(i+1,min(len(ds),i+4)))]
        if not nb: out[x]=v[x]; continue
        med=st.median(nb); r=v[x]/med
        if 0.75<=r<=1.33: out[x]=v[x]
        elif 7.5<=r<=13 and 0.75<=(v[x]/10)/med<=1.33: out[x]=v[x]//10; fixed.append((x,v[x],v[x]//10))
        elif 0.075<=r<=0.133 and 0.75<=(v[x]*10)/med<=1.33: out[x]=v[x]*10; fixed.append((x,v[x],v[x]*10))
        else: dropped.append((x,v[x]))
    return out,fixed,dropped

# 1. «حلب نو» (client: the eleventh file is right, the earlier prices go): every day of the file, the old ones are rejected in SQL
tin,fx,dr=clean(i11['tin'])
rows={('iron-tin-new-free',x):v*10 for x,v in tin.items()}
print('tin',len(tin),min(tin),max(tin),'fixed',fx,'dropped',dr)

# 2. «سنگین» for both «آهن سنگین» and «درب و پنجره آهنی»; cast iron small and turnings
PLAN={'iron-heavy-free':[('11','heavy1'),('11','heavy2'),('10','heavy1'),('10','heavy_cut')],
      'iron-doors-free':[('11','heavy1'),('11','heavy2'),('10','heavy1'),('10','heavy_cut')],
      'cast-iron-small-free':[('10','cast_fine'),('10','cast')],
      'cast-iron-turnings-free':[('11','turn_cast')]}
BAND=0.25
for s,srcs in PLAN.items():
    acc={}
    for f,key in srcs:
        raw=SRC[f].get(key,{})
        if not raw: continue
        c,fx,dr=clean(raw)
        prev=dict(acc)
        def ref(x):
            vals=[L[s][shift(x,o)]/10 for o in range(-7,8) if shift(x,o) in L[s]]+[prev[shift(x,o)] for o in range(-7,8) if shift(x,o) in prev]
            return st.median(vals) if vals else None
        sh=[c[x]/(L[s][x]/10) for x in c if x in L[s]]
        r0=st.median(sh) if len(sh)>=5 else 1.0
        n=far=0
        for x in sorted(c):
            if x in L[s] or x in acc: continue
            rf=ref(x)
            if rf is not None and not (r0*(1-BAND)<=c[x]/rf<=r0*(1+BAND)): far+=1; continue
            acc[x]=c[x]; n+=1
        print(s,f+':'+key,'r0',round(r0,2),'overlap',len(sh),'fixed',len(fx),'noise',len(dr),'added',n,'far',far)
    for x,v in acc.items(): rows[(s,x)]=v*10
    if acc: print(' ->',s,len(acc),min(acc),max(acc))
print(len(rows))
json.dump({f"{s}|{x}":p for (s,x),p in rows.items()},open(S+'rows84.json','w'))

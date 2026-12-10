import re,json,glob,collections,statistics as st,datetime
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
D=datetime.date.fromisoformat
def sh(x,o): return str(D(x)+datetime.timedelta(days=o))
def dd(a,b): return (D(b)-D(a)).days
Lall=collections.defaultdict(dict); Lreal=collections.defaultdict(dict)
for f in sorted(glob.glob('services/api/migrations/00*_*.sql')):
    n=int(f.replace(chr(92),'/').split('/')[-1][:5])
    if n>=87: continue
    for m in re.finditer(r"\('([a-z0-9-]+-free)',\s*'(\d{4}-\d\d-\d\d)',\s*(\d+)\)",open(f,encoding='utf8').read()):
        Lall[m.group(1)].setdefault(m.group(2),int(m.group(3)))
        if n!=85: Lreal[m.group(1)].setdefault(m.group(2),int(m.group(3)))   # 00085 is relation estimates, never a reference
R84=json.load(open(S+'rows84.json'))
tin={k.split('|')[1]:p for k,p in R84.items() if k.startswith('iron-tin-new-free|')}
Lall['iron-tin-new-free']=dict(tin); Lreal['iron-tin-new-free']=dict(tin)
# the derived series (clippings, mill, black) are not references either
METAL={'iron':['iron-chip-turnings','iron-doors','iron-tin-new','iron-light','iron-heavy','iron-loose-turnings','iron-alloy','iron-galvanized','iron-special','iron-super-special','iron-oily-sheet'],
 'copper':['copper-red','copper-telecom','copper-armature','copper-pipe-scrap','copper-melted'],
 'aluminum':['aluminum-soft-scrap','aluminum-profile','aluminum-utensil','aluminum-dry','aluminum-can','aluminum-ring','aluminum-piston','aluminum-radiator','aluminum-soft-turnings','aluminum-dry-turnings']}
TARGETS={'iron':METAL['iron'],'copper':['copper-armature','copper-pipe-scrap'],'aluminum':['aluminum-soft-turnings','aluminum-dry-turnings','aluminum-radiator']}
def real(s): return Lreal.get(s+'-free',{})
def allv(s): return Lall.get(s+'-free',{})
WIN=45
def local_ratio(O,x):
    near=[(abs(dd(d,x)),r) for d,r in O if abs(dd(d,x))<=WIN]
    if len(near)>=3: return st.median(r for _,r in near),'local'
    return None,None
def edge_ratio(O,x):
    srt=sorted(O,key=lambda z:abs(dd(z[0],x)))[:15]
    return st.median(r for _,r in srt),'edge'
def stability(O):
    # how steady the ratio is from one overlap day to the next (median absolute step / median)
    rs=[r for _,r in sorted(O)]
    steps=[abs(b-a) for a,b in zip(rs,rs[1:])]
    med=st.median(rs)
    return st.median(steps)/med if steps else 9
out={}; report=[]
for metal,targets in TARGETS.items():
    for t in targets:
        Tr=real(t); Ta=allv(t)
        cands=[]
        for r in METAL[metal]:
            if r==t or r in TARGETS[metal] and False: continue
            Rr=real(r)
            O=[(d,Tr[d]/Rr[d]) for d in Tr if d in Rr]
            if len(O)<20: continue
            q=stability(O); cands.append((q,r,O,Rr))
        cands.sort(key=lambda z:(z[0],-len(z[3])))
        filled={}; info=[]
        for q,r,O,Rr in cands[:3]:
            if q>0.08: continue
            n=ne=0
            for x in sorted(Rr):
                if x in Ta or x in filled: continue
                ratio,kind=local_ratio(O,x)
                if ratio is None:
                    ratio,kind=edge_ratio(O,x); ne+=1
                else: n+=1
                p=round(Rr[x]*ratio/10000)*10000
                filled[x]=p
            info.append((r,round(q,3),len(O),n,ne))
        for x,p in filled.items(): out[(t+'-free',x)]=p
        report.append((t,'had',len(Ta),'added',len(filled),info))
for r in report: print(r)
print(len(out),collections.Counter(s for s,_ in out))
json.dump({f"{s}|{x}":p for (s,x),p in out.items()},open(S+'rows87.json','w'))

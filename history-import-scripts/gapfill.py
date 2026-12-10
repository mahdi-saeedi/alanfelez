import re,json,glob,collections,statistics as st,datetime
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
D=datetime.date.fromisoformat
def sh(x,o): return str(D(x)+datetime.timedelta(days=o))
def dd(a,b): return (D(b)-D(a)).days
L=collections.defaultdict(dict)
for f in sorted(glob.glob('services/api/migrations/00*_*.sql')):
    n=int(f.replace(chr(92),'/').split('/')[-1][:5])
    if n>=85: continue
    for m in re.finditer(r"\('([a-z0-9-]+-free)',\s*'(\d{4}-\d\d-\d\d)',\s*(\d+)\)",open(f,encoding='utf8').read()):
        L[m.group(1)].setdefault(m.group(2),int(m.group(3)))
R84=json.load(open(S+'rows84.json'))
L['iron-tin-new-free']={k.split('|')[1]:p for k,p in R84.items() if k.startswith('iron-tin-new-free|')}
for k in list(L):                      # only real prices of the site's scrap series
    if k.startswith(('aluminum-lme','copper-lme')): del L[k]
GROUPS={
 'aluminum':['aluminum-soft-scrap','aluminum-profile','aluminum-utensil','aluminum-dry','aluminum-can','aluminum-ring','aluminum-piston','aluminum-radiator','aluminum-soft-turnings','aluminum-dry-turnings'],
 'copper':['copper-red','copper-telecom','copper-armature','copper-pipe-scrap','copper-melted'],
 'lead':['lead-hard','lead-soft','lead-battery-dry','lead-battery-motor'],
 'brass':['brass-white','brass-turnings','brass-radiator','brass-yellow-scrap','brass-mixed'],
 'iron':['iron-chip-turnings','iron-doors','iron-tin-new','iron-light','iron-heavy','iron-loose-turnings','iron-alloy','iron-galvanized','iron-special','iron-super-special','iron-oily-sheet'],
 'cast':['cast-iron-small','cast-iron-turnings']}
# cast iron turnings may also lean on iron (cast iron is an iron alloy; the same channel prices both)
EXTRA_REFS={'cast-iron-turnings':GROUPS['iron']}
EXTEND_TO_REF_START={'aluminum-soft-turnings','aluminum-dry-turnings'}
MINHOLE=30
def metal_of(s):
    for g,l in GROUPS.items():
        if s in l: return g
def val(slug): return L.get(slug+'-free',{})
def ratio_est(t,r,a,b,extend=None):
    """local ratio target/ref around the hole (a,b): median of the real overlap days within 60 days on each side."""
    T=val(t);Rr=val(r)
    def side(lo,hi):
        xs=[T[x]/Rr[x] for x in T if lo<=x<=hi and x in Rr]
        return xs
    if extend:  # before the first real day: use the first 90 days of overlap
        xs=[T[x]/Rr[x] for x in sorted(T) if x in Rr]      # the whole overlap: the relation must hold all along
        return xs,[],None
    left=side(sh(a,-60),a); right=side(b,sh(b,60))
    return left,right,None
def quality(xs):
    if len(xs)<3: return None
    med=st.median(xs); mad=st.median(abs(x-med) for x in xs)
    return mad/med
out={}; report=[]
def fill(t,days,refs,tag):
    filled={}
    scored=[]
    for r in refs:
        if r==t: continue
        Rr=val(r)
        cover=[x for x in days if x in Rr]
        if not cover: continue
        hole=tag
        left,right,_=ratio_est(t,r,tag[0],tag[1],extend=tag[2]=='ext')
        allx=left+right
        q=quality(allx)
        if q is None or len(allx)<6: continue
        if tag[2]=='ext':
            k=len(allx)//3; drift=abs(st.median(allx[-k:])/st.median(allx[:k])-1)
            if q>0.15 or drift>0.15: continue
            score=q+drift/2
        else:
            if not ((len(left)>=2 and len(right)>=2) or max(len(left),len(right))>=6): continue
            if q>0.06: continue
            drift=abs(st.median(right)/st.median(left)-1) if left and right else 0
            if drift>0.12: continue
            score=q
        scored.append((score,r,left,right,cover))
    scored.sort(key=lambda z:(z[0],-len(z[4])))
    info=[]
    for q,r,left,right,cover in scored:
        Rr=val(r); rl=st.median(left) if left else None; rr=st.median(right) if right else None
        if tag[2]=='ext': rl=rr=rl or rr
        if rl is None: rl=rr
        if rr is None: rr=rl
        n=0
        for x in cover:
            if x in filled: continue
            if tag[2]=='ext': ratio=rl
            else:
                span=max(1,dd(tag[0],tag[1])); w=dd(tag[0],x)/span; ratio=rl+(rr-rl)*w
            p=Rr[x]*ratio
            filled[x]=(round(p/10000)*10000,r); n+=1
        if n: info.append((r,round(q,3),len(left),len(right),round(rl,3),round(rr,3),n))
    return filled,info
for g,series in GROUPS.items():
    for t in series:
        T=val(t)
        if not T: continue
        ds=sorted(T)
        refs=[r for r in series]+EXTRA_REFS.get(t,[])
        holes=[(a,b) for a,b in zip(ds,ds[1:]) if dd(a,b)>MINHOLE]
        for a,b in holes:
            days=[]
            allref=set()
            for r in refs:
                if r!=t: allref|=set(x for x in val(r) if a<x<b)
            days=sorted(allref)
            if not days: report.append((t,'hole',a,b,dd(a,b),'no reference has a price there')); continue
            filled,info=fill(t,days,refs,(a,b,'hole'))
            for x,(p,r) in filled.items(): out[(t+'-free',x)]=p
            report.append((t,'hole',a,b,dd(a,b),'filled',len(filled),'of ref days',len(days),info))
        if t in EXTEND_TO_REF_START:
            a=ds[0]
            allref=set()
            for r in refs:
                if r!=t: allref|=set(x for x in val(r) if x<a)
            days=sorted(allref)
            filled,info=fill(t,days,refs,(a,a,'ext'))
            for x,(p,r) in filled.items(): out[(t+'-free',x)]=p
            report.append((t,'extend back from',a,'filled',len(filled),'of ref days',len(days),info))
for r in report: print(r)
print(len(out),collections.Counter(s for s,_ in out))
json.dump({f"{s}|{x}":p for (s,x),p in out.items()},open(S+'rows85.json','w'))

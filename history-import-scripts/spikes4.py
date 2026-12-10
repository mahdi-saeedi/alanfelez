import csv,collections,statistics as st,datetime,json
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/3c3266fdd8bbfb6d/ffb16d48-c667-44cd-ad10-5f4916dbc427/scratchpad/"
D=datetime.date.fromisoformat
def dd(a,b): return (D(b)-D(a)).days
import re,glob
src={}
for f in sorted(glob.glob('services/api/migrations/00*_*.sql')):
    n=int(f.replace(chr(92),'/').split('/')[-1][:5])
    if n>=89: continue
    for m in re.finditer(r"\('([a-z0-9-]+-free)',\s*'(\d{4}-\d\d-\d\d)',\s*(\d+)\)",open(f,encoding='utf8').read()):
        src.setdefault((m.group(1),m.group(2)),n)
data=collections.defaultdict(dict)
for s,d,p in csv.reader(open(S+'before90.csv')): data[s][d]=int(p)
def metal(s): return 'cast-iron' if s.startswith('cast-iron') else s.split('-')[0]
GROUP=collections.defaultdict(list)
for s in data: GROUP[metal(s)].append(s)
def thr(g):
    return 0.10 if g<=3 else min(0.10+0.015*(g-3),0.35)
K=80
def keep_chain(pts,w):
    """largest subset of the days whose neighbours in the subset never differ by more than the allowed jump"""
    n=len(pts); dp=[w[i] for i in range(n)]; prev=[-1]*n
    for i in range(n):
        di,pi=pts[i]
        for j in range(i-1,max(-1,i-K-1),-1):
            dj,pj=pts[j]
            if abs(pi/pj-1)<=thr(dd(dj,di)) and dp[j]+w[i]>dp[i]:
                dp[i]=dp[j]+w[i]; prev[i]=j
    best=max(range(n),key=lambda i:(dp[i],i))
    keep=set(); i=best
    while i!=-1: keep.add(i); i=prev[i]
    return keep
kept={};
for s,v in data.items():
    pts=sorted(v.items())
    cnt=collections.Counter(src.get((s,d)) for d,_ in pts if src.get((s,d)))
    main=cnt.most_common(1)[0][0] if cnt else None
    w=[4 if src.get((s,d))==main else 1 for d,_ in pts]
    k=keep_chain(pts,w)
    kept[s]={pts[i][0] for i in k}
tot=sum(len(v) for v in data.values()); drop=sum(len(data[s])-len(kept[s]) for s in data)
print('series',len(data),'points',tot,'dropped by the chain rule',drop,round(100*drop/tot,1),'%')
WIN=45
def estimate(t,d):
    c=[]
    for r in GROUP[metal(t)]:
        if r==t or d not in kept[r]: continue
        O=[(x,data[t][x]/data[r][x]) for x in kept[t] if x!=d and abs(dd(x,d))<=WIN and x in kept[r]]
        if len(O)<5: continue
        rs=[v for _,v in O]; med=st.median(rs); mad=st.median(abs(v-med) for v in rs)/med
        if mad>0.08: continue
        c.append((mad,r,data[r][d]*med))
    c.sort()
    use=c[:3]
    return (st.median(v for _,_,v in use) if use else None)
fixes=[]
for t in sorted(data):
    for d in sorted(data[t]):
        if d in kept[t]: continue
        p=data[t][d]; est=estimate(t,d)
        if est is None: fixes.append((t,d,p,None)); continue
        new=int(round(est/10000)*10000)
        fixes.append((t,d,p,new))
rep=sum(1 for f in fixes if f[3] is not None); rej=len(fixes)-rep
print('replaced by a ratio estimate:',rep,'| rejected (no clean reference that day):',rej)
by=collections.Counter(f[0] for f in fixes)
for s,n in sorted(by.items(),key=lambda z:-z[1])[:12]: print(f"   {s:32} {n:4} of {len(data[s])}")
json.dump(fixes,open(S+'fixes3.json','w'))

# second pass: the estimates may not fit their neighbours: keep the largest consistent chain again, reject the rest
final={}; rejected2=0
for t in sorted(data):
    cur=dict(data[t])
    for tt,d,p,new in fixes:
        if tt==t:
            if new is None: cur.pop(d,None)
            else: cur[d]=new
    pts=sorted(cur.items())
    w=[4 if d in kept[t] else 1 for d,_ in pts]
    k=keep_chain(pts,w)
    final[t]={pts[i][0]:pts[i][1] for i in k}
    rejected2+=len(pts)-len(k)
print('second pass rejected',rejected2)
out=[]   # (series, date, old, new|None) against the ORIGINAL data
for t in sorted(data):
    for d,p in data[t].items():
        if d not in final[t]: out.append((t,d,p,None))
        elif final[t][d]!=p: out.append((t,d,p,final[t][d]))
rep=sum(1 for o in out if o[3] is not None); rej=len(out)-rep
print('FINAL vs original: replaced',rep,'rejected',rej,'of',tot,'points =',round(100*len(out)/tot,1),'%')
worst=[]
for s2,v in final.items():
    ds=sorted(v)
    for x,y in zip(ds,ds[1:]):
        g=dd(x,y); ch=abs(v[y]/v[x]-1)
        if ch>thr(g)+1e-9: worst.append((round(ch,3),s2,x,y))
print('jumps over the limit after everything:',len(worst))
by=collections.Counter(o[0] for o in out)
for s2,n in sorted(by.items(),key=lambda z:-z[1])[:8]: print(f"   {s2:32} {n:4} of {len(data[s2])}")
t=final['aluminum-can-free']; print('can Apr-May 2025',[(d[5:],t[d]//10000) for d in sorted(t) if '2025-04-24'<=d<='2025-05-12'])
t=final['aluminum-piston-free']; print('piston 2026-06..08',[(d[5:],t[d]//10000) for d in sorted(t) if '2026-06-01'<=d<='2026-06-30'])
json.dump(out,open(S+'fixes_final.json','w'))

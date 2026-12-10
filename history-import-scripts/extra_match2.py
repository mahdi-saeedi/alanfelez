import json,re,collections,sys
ex=json.load(open('C:/Users/MOHAMAD/AppData/Local/Temp/claude/s/419469017479/scratchpad/extra.json',encoding='utf-8'))
t=open('services/api/migrations/00057_iron_products.sql',encoding='utf-8').read()
site=[(s,n,g) for s,n,g in re.findall(r"\('(iron-mkt-\d+)', '([^']+)', 'intermediate', '([^']+)', 'free'",t) if g!='میلگرد آجدار']
GRADE={'ST37','ST52','ST12','CK45','A1','A2','A3','st37','st52','st12'}
STOP={'میل','میلیمتر','میلی','متر','متری','ضخامت','عرض','اینچ','سایز','کارخانه','بنگاه','تهران','اصفهان','شاخه','کلاف','درزدار','درز','مستقیم','نوردی','برش','خورده','kg','فابریک','شیت','رول'}|GRADE
def norm(n):
    n=n.replace('ي','ی').replace('ك','ک').replace('٫','.')
    n=re.sub(r'(\d)\s*[*xX×]\s*(\d)',r'\1*\2',n)
    return n
def words(n): return [w for w in re.split(r'[\s\-_/،()]+',norm(n)) if w]
def fgroup(fa):
    w=fa.split()[0]
    return {'ورق':'sheet','لوله':'pipe','نبشی':'angle','تیرآهن':'ibeam','ناودانی':'chan','تسمه':'strip'}.get(w) or ('plain' if fa.startswith('میلگرد ساده') else 'alloy')
SG={'ورق سیاه':'sheet','ورق روغنی':'sheet','ورق رنگی':'sheet','لوله درزدار':'pipe','نبشی':'angle','تیرآهن':'ibeam','ناودانی':'chan','تسمه نوردی':'strip','میلگرد ساده (بدون آج)':'plain','میلگرد آلیاژی':'alloy'}
def key(g,n,en=None,site_side=False):
    w=words(n); ws=set(w)
    if en is not None: ch='F' if 'Factory' in en else ('A' if 'Agency' in en else '?')
    else: ch='F' if 'کارخانه' in ws else ('A' if 'بنگاه' in ws else '?')
    if g=='pipe':
        if site_side:
            ch='A' if w[-1]=='تهران' else 'F'
        w=[x for x in w if x not in STOP and x not in ('تهران','اصفهان','سپنتا','سپاهان','زنجان','صابری')]
        return (g,ch,tuple(sorted(w)))
    if g=='strip':
        th=re.search(r'ضخامت (\S+)|^تسمه (\S+)',norm(n));
        wd=re.search(r'عرض (\d+)|x(\d+)|(\d+)x',norm(n))
        return (g,tuple(sorted(x for x in w if x not in STOP)),ch)
    w=[x for x in w if x not in STOP]
    return (g,ch,tuple(sorted(w)))
S=collections.defaultdict(list);F=collections.defaultdict(list)
for s,n,g in site: S[key(SG[g],n,site_side=True)].append((s,n))
for en,(fa,c,dt) in ex.items(): F[key(fgroup(fa),fa,en)].append((en,fa))
res=collections.defaultdict(lambda:[0,0,0])
fonly=[];sonly=[];pairs=[]
for k in set(S)|set(F):
    a,b=F.get(k,[]),S.get(k,[])
    r=res[k[0]];r[0]+=min(len(a),len(b));
    for x,y in zip(a,b): pairs.append((x,y))
    fonly+=a[len(b):];sonly+=b[len(a):]
    r[1]+=max(0,len(a)-len(b));r[2]+=max(0,len(b)-len(a))
for g,r in res.items(): print(g,'matched',r[0],'file-only',r[1],'site-only',r[2])
print('total pairs',len(pairs),len(fonly),len(sonly))
json.dump({'pairs':pairs,'fonly':fonly,'sonly':sonly},open('C:/Users/MOHAMAD/AppData/Local/Temp/claude/s/419469017479/scratchpad/match2.json','w',encoding='utf-8'),ensure_ascii=False)

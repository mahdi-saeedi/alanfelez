# Compares the products of the client's file extra_products_history_long_en.csv with the site's iron intermediate products (00057, rebar excluded).
import json,re,collections,sys
SC='C:/Users/MOHAMAD/AppData/Local/Temp/claude/s/419469017479/scratchpad/'
ex=json.load(open(SC+'extra.json',encoding='utf-8'))
t=open('services/api/migrations/00057_iron_products.sql',encoding='utf-8').read()
site=[(s,n,g) for s,n,g in re.findall(r"\('(iron-mkt-\d+)', '([^']+)', 'intermediate', '([^']+)', 'free'",t) if g!='میلگرد آجدار']
STOP={'میل','میلیمتر','میلی','متر','متری','ضخامت','عرض','اینچ','سایز','کارخانه','بنگاه','تهران','اصفهان','شاخه','کلاف','درزدار','درز','مستقیم','فابریک'}
GRADE={'ST37','ST52','ST12','CK45','A1','A2','A3'}
def norm(n):
    n=n.replace('ي','ی').replace('ك','ک')
    n=re.sub(r'(\d)/(\d)',r'\1/\2',n)
    return n
def toks(n):
    n=norm(n)
    n=re.sub(r'(\d+)\s*[*xX×]\s*(\d+)',lambda m:'*'.join(sorted([m[1],m[2]],key=int)),n)
    return {w for w in re.split(r'[\s\-_،()]+',n) if w and w not in STOP and not re.fullmatch(r'\d+kg',w)}
G={'ورق سیاه':'sheet','ورق روغنی':'sheet','ورق رنگی':'sheet','لوله درزدار':'pipe','نبشی':'angle','تیرآهن':'ibeam','ناودانی':'chan','تسمه نوردی':'strip','میلگرد ساده (بدون آج)':'plain','میلگرد آلیاژی':'alloy'}
def fgroup(fa):
    return {'ورق':'sheet','لوله':'pipe','نبشی':'angle','تیرآهن':'ibeam','ناودانی':'chan','تسمه':'strip'}.get(fa.split()[0]) or ('plain' if fa.startswith('میلگرد ساده') else 'alloy')
CITY={'تهران','اصفهان','سپنتا','سپاهان','زنجان','صابری'}
def skey(g,n):
    ws=norm(n).split()
    ch='A' if 'بنگاه' in ws or (g=='pipe' and ws[-1]=='تهران') else ('F' if 'کارخانه' in ws or g=='pipe' else '?')
    if g=='strip':
        th=re.match(r'تسمه (\S+)',n); wd=re.search(r'عرض (\d+)',n)
        kind='roll' if 'نوردی' in n else 'other'
        return ('strip',kind,th and th[1],wd and wd[1],ch)
    if g=='pipe':
        kind='gasapi' if 'API' in ws else 'gashome' if 'خانگی' in ws else 'gas' if 'گاز' in ws else 'water' if 'آب' in ws else 'ind'
        m=re.search(r'مستقیم (?:تست (?:گاز|آب)(?: API| خانگی)?|صنعتی)?\s*(.*?) اینچ ضخامت (\S+)',n)
        return ('pipe',kind,m and m[1],m and m[2],ch)
    return None
def fkey(g,fa,en):
    ch='F' if 'Factory' in en else ('A' if 'Agency' in en else '?')
    if g=='strip':
        m=re.search(r'(\d+)x(\d+)',fa); return ('strip','roll',m[1],m[2],ch)
    if g=='pipe':
        ws=fa.split()
        kind='gasapi' if 'API' in ws else 'gashome' if 'خانگی' in ws else 'gas' if 'گاز' in ws else 'water' if 'آب' in ws else 'ind'
        m=re.search(r'لوله درزدار (.*?) (?:اینچ )?ضخامت (\S+)',fa)
        return ('pipe',kind,m and m[1].replace(' اینچ',''),m and m[2],ch)
    return None
S=[(s,n,G[g],toks(n),skey(G[g],n)) for s,n,g in site]
used=set();pairs=[];fonly=[]
for en,(fa,c,dt) in ex.items():
    g=fgroup(fa);ft=toks(fa);fc='F' if 'Factory' in en else ('A' if 'Agency' in en else '?')
    k=fkey(g,fa,en)
    if k:
        cand=[x for x in S if x[0] not in used and x[2]==g and x[4] and x[4][1:4]==k[1:4] and x[4][4]==k[4]]
        if g=='pipe': cand=[x for x in S if x[0] not in used and x[2]=='pipe' and x[4][1]==k[1] and str(x[4][2]).replace(' اینچ','')==str(k[2]) and x[4][3]==k[3] and x[4][4]==k[4]]
    else:
        cand=[x for x in S if x[0] not in used and x[2]==g and ft<=x[3] and (fc=='?' or not re.search('کارخانه|بنگاه',x[1]) or (fc=='F')==('کارخانه' in x[1]))]
    if cand:
        b=min(cand,key=lambda x:(len(x[3]-ft),x[0])); used.add(b[0]); pairs.append((en,fa,b[0],b[1]))
    else: fonly.append((en,fa))
sonly=[(x[0],x[1],x[2]) for x in S if x[0] not in used]
print('pairs',len(pairs),'file only',len(fonly),'site only',len(sonly))
c=collections.defaultdict(lambda:[0,0,0])
for p in pairs:c[fgroup(p[1])][0]+=1
for p in fonly:c[fgroup(p[1])][1]+=1
for p in sonly:c[p[2]][2]+=1
for g,r in c.items(): print(g,'matched',r[0],'file-only',r[1],'site-only',r[2])
json.dump({'pairs':pairs,'fonly':fonly,'sonly':sonly},open(SC+'match3.json','w',encoding='utf-8'),ensure_ascii=False)

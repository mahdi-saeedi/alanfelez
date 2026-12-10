import json,re,collections,sys
ex=json.load(open('C:/Users/MOHAMAD/AppData/Local/Temp/claude/s/419469017479/scratchpad/extra.json',encoding='utf-8'))
t=open('services/api/migrations/00057_iron_products.sql',encoding='utf-8').read()
site=[(s,n,g) for s,n,g in re.findall(r"\('(iron-mkt-\d+)', '([^']+)', 'intermediate', '([^']+)', 'free'",t) if g!='میلگرد آجدار']
STOP={'میل','میلیمتر','میلی','متر','متری','ضخامت','عرض','اینچ','سایز','کارخانه','بنگاه','تهران','اصفهان','فابریک','شاخه','کلاف'}
def toks(n):
    n=n.replace('ي','ی').replace('ك','ک')
    n=re.sub(r'(\d)\s*[*xX×]\s*(\d)',r'\1*\2',n)
    return {w for w in re.split(r'[\s\-_/،()]+',n) if w and w not in STOP}
def chan(s): return 'F' if 'کارخانه' in s else ('A' if 'بنگاه' in s else '?')
def fchan(en): return 'F' if 'Factory' in en else ('A' if 'Agency' in en else '?')
def grp(n):
    w=n.split()[0]; 
    return {'ورق':'sheet','لوله':'pipe','نبشی':'ang','تیرآهن':'ibeam','ناودانی':'chan','تسمه':'strip'}.get(w) or ('plain' if n.startswith('میلگرد ساده') else 'alloy')
def sgrp(g,n):
    return {'ورق سیاه':'sheet','ورق روغنی':'sheet','ورق رنگی':'sheet','لوله درزدار':'pipe','نبشی':'ang','تیرآهن':'ibeam','ناودانی':'chan','تسمه نوردی':'strip','میلگرد ساده (بدون آج)':'plain','میلگرد آلیاژی':'alloy'}[g]
S=[(s,n,sgrp(g,n),toks(n),chan(n)) for s,n,g in site]
used=set();pairs=[];fonly=[]
for en,(fa,c,dt) in ex.items():
    ft=toks(fa);fg=grp(fa);fc=fchan(en)
    cand=[x for x in S if x[0] not in used and x[2]==fg and ft<=x[3] and (fc=='?' or x[4]=='?' or x[4]==fc)]
    if cand:
        b=min(cand,key=lambda x:(len(x[3]-ft),x[0])); used.add(b[0]); pairs.append((en,fa,b[0],b[1]))
    else: fonly.append((en,fa))
sonly=[x for x in S if x[0] not in used]
print('pairs',len(pairs),'file only',len(fonly),'site only',len(sonly))
json.dump({'pairs':pairs,'fonly':fonly,'sonly':[(x[0],x[1]) for x in sonly]},open('C:/Users/MOHAMAD/AppData/Local/Temp/claude/s/419469017479/scratchpad/match.json','w',encoding='utf-8'),ensure_ascii=False)
for en,fa in fonly[:40]: print('F',en,'|',fa)
for x in sonly[:40]: print('S',x[0],x[1])

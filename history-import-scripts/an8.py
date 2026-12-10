import re,json,glob,collections,statistics,datetime
def j2g(jy,jm,jd):
    jy-=979;jm-=1;jd-=1
    jdn=365*jy+jy//33*8+(jy%33+3)//4
    for i in range(jm): jdn+=31 if i<6 else 30
    jdn+=jd
    gdn=jdn+79;gy=1600+400*(gdn//146097);gdn%=146097;leap=True
    if gdn>=36525:
        gdn-=1;gy+=100*(gdn//36524);gdn%=36524
        if gdn>=365: gdn+=1
        else: leap=False
    gy+=4*(gdn//1461);gdn%=1461
    if gdn>=366: leap=False;gdn-=1;gy+=gdn//365;gdn%=365
    ms=[31,29 if leap else 28,31,30,31,30,31,31,30,31,30,31];i=0
    while gdn>=ms[i]: gdn-=ms[i];i+=1
    return datetime.date(gy,i+1,gdn+1)
rows=json.load(open('col8.json',encoding='utf8'))
# re-read raw to fix split dates
t=open('f8.txt',encoding='utf8').read()
def norm(s):
    s=s.translate(str.maketrans('۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩','01234567890123456789')).replace('ي','ی').replace('ك','ک')
    return re.sub(r'[\u200c\u200b\u200e\u200f\u202a-\u202e]',' ',s)
msgs=re.split(r'(?=\[\d{4}/\d\d/\d\d \d+:\d\d [^\]]*\] قیمت ضایعات فلزی هویدا[^:]*:)',norm(t))
ITEMS={
 'shakheh':r'(?:آلومینیوم\s+نرم\s*)?شاخه بار فقط عمده ساختمانی',
 'brass_lbar':r'برنج لبار','copper_melted':r'مس ذوبی','copper_wire':r'مس مفتول',
 'dry_shufazh':r'خشک شوفاژ','dry_fine':r'خشکه ریز','dry_coarse':r'خشک یکدست درشت',
 'piston':r'سر سیلندر و پیستون','ring':r'رینگ اسپورت ماشین','lead_soft':r'سرب نرم',
 'trans_core':r'ترانس هسته','wire_afshan':r'سیم افشان ساختمان','wire_mixed':r'سیم درهم',
 'nama':r'نما ساختمان مشکی قدیمی','rani':r'رانی بار','brass_rad':r'رادیاتور برنجی',
 'steel':r'استیل\s+نگیر','daghooni':r'داغونی بار','dynamo':r'دینام پوسته چدنی'}
IRON={'heavy':r'سنگین(?!\s*برشی)','heavy_cut':r'سنگین برشی','light':r'سبک','fridge':r'یخچال','cast_pipe':r'لوله چدنی','tin':r'حلب','rebar':r'کشش و میلگرد'}
data=collections.defaultdict(dict); idata=collections.defaultdict(dict); skipped=[]
for m in msgs:
    kind=None
    if 'فلزات رنگی هویدا تاریخ' in m: kind='c'
    elif 'قیمت آهن ضایعات' in m and 'سنگین' in m: kind='i'
    else: continue
    d=re.search(r'امروز\s+\S+(?:\s+\S+)?\s+(1[34]\d\d)/(\d\d)/(\d\s?\d)',m)
    if not d: skipped.append(m[:120]);continue
    g=j2g(int(d.group(1)),int(d.group(2)),int(d.group(3).replace(' ','')))
    body=m[d.end():]
    e=re.search(r'آدرس ما|لطفااا|۰۹۱۲|09122',body); body=body[:e.start()] if e else body
    for k,pat in (ITEMS if kind=='c' else IRON).items():
        pat=pat.replace(' ',r'\s+')
        mm=re.search(pat+r'[\s\.\-:🔻🔺p]*?(?:عمده بالاتر|نا\s?مشخص|به بالا|بالاتر)?[\s\.\-:🔻🔺p]*?(\d{2,5})(?!\d)',body)
        if mm:
            (data if kind=='c' else idata)[k].setdefault(str(g),[]).append(int(mm.group(1)))
print('skipped',len(skipped))
res={}
for store,name in ((data,'colored'),(idata,'iron')):
    print('=====',name)
    for k,v in store.items():
        ds=sorted(v); conflicts=sum(1 for d in v if len(set(v[d]))>1)
        vals=[v[d][-1] for d in ds]
        print(f"{k:14} days={len(ds):3} {ds[0]}..{ds[-1]} min={min(vals)} max={max(vals)} conflictDays={conflicts}")
json.dump({'c':{k:{d:v[-1] for d,v in x.items()} for k,x in data.items()},'i':{k:{d:v[-1] for d,v in x.items()} for k,x in idata.items()}},open('d8.json','w'))

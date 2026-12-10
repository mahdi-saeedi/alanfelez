import json,re,collections
S="C:/Users/MOHAMAD/AppData/Local/Temp/claude/fc7903c505872b08/f5553b6a-927d-4948-95ab-397bb3dd5987/scratchpad/"
def norm(s): return s.replace('ي','ی').replace('ك','ک').replace('\u200c',' ').replace('ٔ','')
# words that open a company name and move to the end in reverse order: «صنایع فولاد کاوه» -> «Kaveh Steel Industries»
HEAD={'شرکت':'Company','مجتمع':'Complex','گروه':'Group','صنایع':'Industries','تعاونی':'Cooperative','تولیدی':'Manufacturing','بازرگانی':'Trading',
'صنعتی':'Industrial','معدنی':'Mining','فولاد':'Steel','فولادی':'Steel','آهن':'Iron','ذوب':'Smelting','نورد':'Rolling','روی':'Zinc','مس':'Copper',
'آلومینیوم':'Aluminum','شمش':'Ingot','سرب':'Lead','پولاد':'Steel','کارخانجات':'Factories','کارخانه':'Factory','کارگاه':'Workshop','فولادسازان':'Steelmakers',
'ملی':'National','توسعه':'Development','گسترش':'Expansion','فرآوری':'Processing','مدیریت':'Management','ریخته':'Casting','گری':'','سازمان':'Organization','کارخانه':'Factory'}
W={
'صنعت':'Sanat','ایساتیس':'Isatis','ابهر':'Abhar',
'و':'and','در':'in','تا':'to','وصنعتی':'and Industrial','وبختیاری':'and Bakhtiari',
'آذر':'Azar','آریا':'Aria','ایران':'Iran','ایرانیان':'Iranian','پارس':'Pars','گلپایگان':'Golpayegan','آسیا':'Asia','البرز':'Alborz','کابل':'Cable','راد':'Rad',
'کویر':'Kavir','سازان':'Sazan','صبا':'Saba','جهان':'Jahan','بناب':'Bonab','نوین':'Novin','شرق':'Sharq','سپهر':'Sepehr','سیم':'Wire','اصفهان':'Esfahan',
'جنوب':'South','صدرا':'Sadra','پاسارگاد':'Pasargad','غدیر':'Ghadir','استیل':'Steel','معادن':'Mines','تجارت':'Trade','سیرجان':'Sirjan','حدید':'Hadid','گستر':'Gostar',
'غرب':'West','نگین':'Negin','سهند':'Sahand','آذربایجان':'Azerbaijan','درپاد':'Darpad','تاکستان':'Takestan','آلیاژ':'Alloy','فن':'Technology','آوری':'','فلز':'Felez',
'گهر':'Gohar','افق':'Ofogh','خاورمیانه':'Middle East','الماس':'Almas','ایده':'Ideal','آل':'','تولید':'Production','جم':'Jam','کیمیا':'Kimia','کاشان':'Kashan','کاسپین':'Caspian',
'نور':'Noor','کاویان':'Kavian','آلیاژی':'Alloy','اردکان':'Ardakan','پردیس':'Pardis','سپاهان':'Sepahan','چهارمحال':'Chaharmahal','پروفیل':'Profile','سمنان':'Semnan',
'توس':'Tous','لوله':'Pipe','پارسیان':'Parsian','رازی':'Razi','آرتا':'Arta','فدک':'Fadak','کوهرنگ':'Koohrang','زاگرس':'Zagros','اسپادانا':'Spadana','سبلان':'Sabalan',
'پردازان':'Pardazan','ثامن':'Samen','پایتخت':'Paytakht','دنیای':'Donyaye','آریان':'Aryan','شاهرود':'Shahrood','میلگرد':'Rebar','بافق':'Bafgh','سدید':'Sadid','سفید':'Sefid',
'دشت':'Dasht','خلیج':'Gulf','فارس':'Persian','شمس':'Shams','مهر':'Mehr','سپند':'Sepand','مجید':'Majid','کرمان':'Kerman','نوسازی':'Renovation','سپنتا':'Sepanta',
'ظفر':'Zafar','آذرخش':'Azarakhsh','امیرکبیر':'Amirkabir','غلتک':'Roller','خراسان':'Khorasan','گلستان':'Golestan','میلاد':'Milad','هفت':'Haft','آرا':'Ara','فرا':'Fara',
'طرح':'Tarh','خدمات':'Services','گیلان':'Gilan','اطلس':'Atlas','خوزستان':'Khuzestan','اروند':'Arvand','دشتستان':'Dashtestan','ناب':'Nab','فجر':'Fajr','لاهور':'Lahoor',
'کوهستان':'Kouhestan','بارثاوا':'Barsava','آتیه':'Atieh','ارس':'Aras','دقیقی':'Daghighi','مهندسی':'Engineering','نوید':'Navid','پارت':'Part','زنده':'Zayandeh','رود':'Rood',
'ماهان':'Mahan','کاران':'Karan','کیهان':'Keyhan','شیمی':'Chemistry','غلطک':'Roller','امین':'Amin','نبش':'Angle','آذرنبش':'Azarnabsh','آلومراد':'Alumrad','آلومینای':'Alumina of',
'المهدی':'Almahdi','ایرالکو':'IRALCO','ساز':'Maker','آلات':'Equipment','جی':'G','کار':'Kar','خوراسگان':'Khorasgan','ارفع':'Arfa','آکام':'Akam','سوله':'Soleh','احیا':'Reduction',
'زمین':'Zamin','احیاء':'Reduction','بافت':'Baft','ارابه':'Arabeh','نسیم':'Nasim','هگمتانه':'Hegmataneh','اروم':'Oroum','اطمینان':'Etminan','اسپادان':'Spadan','الوند':'Alvand',
'ایمن':'Iman','قطعه':'Parts','گلپا':'Golpa','بابک':'Babak','پیشگام':'Pishgam','اصل':'Asl','برنا':'Borna','بهپویان':'Behpouyan','رادمهر':'Radmehr','بویر':'Boyer','تات':'Tat',
'ترکیب':'Tarkib','میعاد':'Miad','سریر':'Sarir','تماس':'Tamas','گل':'Gol','تارا':'Tara','یادگار':'Yadegar','پدر':'Pedar','خیام':'Khayyam','نیشابور':'Neyshabur',
'بندرعباس':'Bandar Abbas','سیمکات':'Simkat','شهاب':'Shahab','اسپریس':'Espris','سپید':'Sepid','فراب':'Farab','کیمیای':'Kimiaye','خالص':'Khales','آرمان':'Arman','بوئین':'Buin',
'زهرا':'Zahra','یاقوت':'Yaghout','احیای':'Reduction of','قشم':'Qeshm','ایجرود':'Ijroud','تال':'Tal','زرفام':'Zarfam','شیرکوه':'Shirkouh','گران':'Gran','رنگین':'Rangin',
'راشا':'Rasha','نیکان':'Nikan','رسانا':'Resana','اشتهارد':'Eshtehard','ره':'Rah','پویان':'Pouyan','راه':'Rah','ابریشم':'Abrisham','رهاورد':'Rahavard','آسان':'Asan','اراک':'Arak',
'روئین':'Rouin','طلای':'Talaye','پرور':'Parvar','گداز':'Godaz','دقیق':'Precision','مهریز':'Mehriz','زر':'Zar','خاتم':'Khatam','سما':'Sama','شاهین':'Shahin','سیما':'Sima',
'سینا':'Sina','آریانا':'Ariana','شایسته':'Shayesteh','بریس':'Bris','زرند':'Zarand','چادرملو':'Chadormalu','سیناد':'Sinad','میهن':'Mihan','شیراز':'Shiraz','صانع':'Sane',
'محور':'Mehvar','منظومه':'Manzoumeh','آلوم':'Alum','رول':'Roll','آلومرول':'Alumroll','تیام':'Tiam','سرمد':'Sarmad','ابرکوه':'Abarkouh','گرم':'Hot','خمسه':'Khamseh',
'شکوه':'Shokouh','قم':'Qom','توان':'Tavan','آور':'Avar','شهریار':'Shahriyar','مشیز':'Meshiz','بردسیر':'Bardsir','هیربد':'Hirbod','زرندیه':'Zarandieh','چدن':'Cast Iron',
'بهمن':'Bahman','سیستان':'Sistan','تیکمه':'Tikmeh','داش':'Dash','کبکان':'Kabkan','کوهپایه':'Kouhpayeh','امیرآباد':'Amirabad','مبین':'Mobin','سان':'San','شهید':'Shahid',
'باهنر':'Bahonar','مفتولی':'Rod','شادگان':'Shadegan','علی':'Ali','غریب':'Gharib','درخشان':'Derakhshan','تخت':'Takht','گنبد':'Gonbad','مواد':'Materials','پیروان':'Peyrovan',
'فراز':'Faraz','دنا':'Dena','آمیتیس':'Amitis','تلاشگران':'Talashgaran','فناوران':'Technologists','آمیژه':'Amizheh','فناوری':'Technology','آذین':'Azin','آذران':'Azaran',
'آناهیتا':'Anahita','ارگ':'Arg','امیر':'Amir','امیرکبیرخزر':'Amirkabir Khazar','اکسین':'Oxin','بوتیای':'Boutia','تاراز':'Taraz','جاوید':'Javid','خرم':'Khorram','آباد':'Abad',
'خرمدشت':'Khorramdasht','گالوانیزه':'Galvanized','رواق':'Revagh','منظر':'Manzar','روهینا':'Rouhina','سازی':'Making','چهار':'Chahar','محال':'Mahal','صائب':'Saeb','عتیق':'Atigh',
'نی':'Ney','ریز':'Riz','مبارکه':'Mobarakeh','هرمزگان':'Hormozgan','تپه':'Tappeh','کیش':'Kish','دامغان':'Damghan','خوارزمی':'Kharazmi','فولادتابان':'Tabaan Steel','کیوان':'Keyvan',
'قائم':'Ghaem','منطقه':'Zone','آزاد':'Free','انزلی':'Anzali','دهشیر':'Dehshir','بیستون':'Bisotun','خزر':'Khazar','ویان':'Vian','انگوران':'Angouran','آبادگان':'Abadegan',
'آرش':'Arash','الیگودرز':'Aligoodarz','سامان':'Saman','مشهد':'Mashhad','نفیس':'Nafis','حجت':'Hojat','اندود':'Coated','نطنز':'Natanz','مبداء':'Mabda','مسبار':'Mesbar','مهرگان':'Mehregan',
'سهیل':'Soheil','سازه':'Structure','نوآور':'Innovative','خاوران':'Khavaran','سنگانه':'Sanganeh','ساختمانی':'Construction','پارسه':'Parseh','مقاطع':'Sections','قطعات':'Parts',
'اهواز':'Ahvaz','یاوران':'Yavaran','فرآیند':'Process','پژوهان':'Pazhouhan','زنگان':'Zangan','گیتی':'Giti','نیک':'Nik','صدرای':'Sadra','هما':'Homa','ورق':'Sheet','خودروی':'Automotive',
'بختیاری':'Bakhtiari','اکسید':'Oxide','شکوهیه':'Shokouhieh','پرنو':'Parno','شمالی':'North','سبزوار':'Sabzevar','یاران':'Yaran','پارمیدا':'Parmida','پالش':'Palesh','پرتو':'Partow',
'پرشین':'Persian','ژرف':'Zharf','نگار':'Negar','کاوش':'Kavosh','اتصالات':'Fittings','چدنی':'Cast Iron','کلاچ':'Clutch','کالسیمین':'Calcimin','کانه':'Kaneh','آرایی':'Arayi',
'کاوشگران':'Kavoshgaran','کیان':'Kian','صدر':'Sadr','مهام':'Maham','ماهد':'Mahed','ساتراپ':'Satrap','ثقفی':'Saghafi','صبح':'Sobh','کابلسازی':'Cable Making','ابتکار':'Ebtekar',
'دانیال':'Daniel','بوتیل':'Butyl','مهندسین':'Engineers','بهروش':'Behravesh','اندیشان':'Andishan','خاور':'Khavar','میانه':'Miyaneh','گیل':'Gil','شمال':'Shomal',
'کاوه':'Kaveh','زنجان':'Zanjan','تبریز':'Tabriz','یزد':'Yazd','سازان':'Sazan','پروفیل':'Profile','دنیا':'Donya','کوهرنگ':'Koohrang','زنده':'Zayandeh'}
TYPE={'میلگرد':'Rebar','شمش':'Ingot','تیرآهن':'Beam','تیراهن':'Beam','طول':'Length','کوتاه':'Short','بلوم':'Bloom','و':'and','آلیاژ':'Alloy','تا':'to','کلاف':'Coil','آلیاژی':'Alloy',
'سبد':'Basket','بال':'Flange','پهن':'Wide','نبشی':'Angle','نیمه':'Semi','سبک':'Light','ورق':'Sheet','ناودانی':'Channel','روی':'Zinc','بیلت':'Billet','آهن':'Iron','گرم':'Hot Rolled',
'مس':'Copper','مخلوط':'Mixed','متوسط':'Medium','ریل':'Rail','آلومینیوم':'Aluminum','مفتول':'Rod','سرب':'Lead','مسی':'Copper','سرد':'Cold Rolled','گالوانیزه':'Galvanized','خودرو':'Automotive',
'هیدروکسید':'Hydroxide','کم':'Low','عیار':'Grade','سرباره':'Slag','کاتد':'Cathode','اسفنجی':'Sponge','تختال':'Slab','لوازم':'Appliance','خانگی':'Household','ساده':'Plain','صنعتی':'Industrial',
'شاخه':'Straight','پوندی':'Pound','اکسید':'Oxide','خاک':'Ore','اسلب':'Slab','سیم':'Wire','چدن':'Cast Iron','بریکت':'Briquette','رنگی':'Colored','شیب':'Sloped','دار':'','قلع':'Tin','اندود':'Coated',
'نوردکاران':'Nordkaran','سنگین':'Heavy','شیبدار':'Sloped'}
def tr_type(name):
    n=norm(name)
    for a,b in (('شمش بلوم','Bloom Ingot'),('شمش آلیاژ','Alloy Ingot'),('شمش روی','Zinc Ingot'),('شمش سرب','Lead Ingot'),('خاک روی','Zinc Ore'),('طول کوتاه','Short Length'),('میلگرد آلیاژی','Alloy Rebar'),('میلگرد کلاف','Coil Rebar'),('سبد میلگرد','Rebar Basket')):
        n=n.replace(a,b)
    n=n.replace('،',', ')
    n=re.sub(r'(?<=\d)\s*و\s*(?=\d)',' and ',n)
    n=re.sub(r'(?<=\d)\s*تا\s*(?=\d)',' to ',n)
    def rep(m):
        w=m.group(0); return w if re.match('[A-Za-z]',w) else TYPE.get(w,'?'+w+'?')
    out=re.sub(r'[\u0600-\u06FF]+',rep,n)
    out=out.replace('،',',')
    return re.sub(r'\s+',' ',out).strip()
def tr_prod(p):
    n=norm(p)
    if re.search('[A-Za-z]',n) and not re.search('[\u0600-\u06FF]',n): return n
    # parentheses inside the producer name: translate the inside the same way
    def one(seg):
        ws=re.findall(r'[\u0600-\u06FF]+',seg)
        heads=[]; i=0
        while i<len(ws) and ws[i] in HEAD or (i<len(ws) and ws[i]=='و' and heads and i+1<len(ws) and ws[i+1] in HEAD):
            heads.append('and' if ws[i]=='و' else HEAD[ws[i]]); i+=1
        rest=ws[i:]
        rest_en=' '.join(x for x in (W.get(w,HEAD.get(w,'?'+w+'?')) for w in rest) if x)
        head_en=' '.join(x for x in reversed(heads) if x)
        return re.sub(r'\s+',' ',(rest_en+' '+head_en).strip())
    m=re.match(r'^(.*?)\((.*)\)\s*$',n)
    if m: return (one(m.group(1))+' ('+one(m.group(2))+')').strip()
    return one(n)
if __name__=='__main__':
    a=json.load(open(S+'ime_syms.json')); b=[o for o in json.load(open(S+'steel_syms.json')) if '-dri' not in o['slug']]
    P=json.load(open(S+'producers.json')); pe={p:tr_prod(p) for p in P}
    names={o['name'] for o in a+b}; ne={n:tr_type(n) for n in names}
    bad=[(k,v) for k,v in list(pe.items())+list(ne.items()) if '?' in v or re.search('[\u0600-\u06FF]',v)]
    print('untranslated:',len(bad)); print(bad[:25])
    import random; random.seed(1)
    for k in random.sample(list(pe),14): print(k,'->',pe[k])
    for k in random.sample(list(ne),12): print(k,'->',ne[k])
    json.dump({'prod':pe,'type':ne},open(S+'en_maps.json','w'),ensure_ascii=False)

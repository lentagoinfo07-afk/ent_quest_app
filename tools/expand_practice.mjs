// Generate only the extra practice sections. Existing IDs and student progress stay intact.
import {expandBank} from './bank.mjs';
import {extend} from './history_practice.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
const dir=new URL('../assets/data/course/',import.meta.url);
const path=id=>new URL(id+'.json',dir);
const index=JSON.parse(fs.readFileSync(path('index')));
index.sections=index.sections.filter(s=>!s.id.startsWith('practice-'));
const lang=['ru','kk','en'];
const tr=f=>Object.fromEntries(lang.map((l,i)=>[l,f(i,l)]));
const t=s=>tr(i=>s.split('|')[i]);
const seq=n=>Array.from({length:n},(_,i)=>i);
function shuffled(a,seed){
 const b=a.slice();
 for(let i=b.length-1;i>0;i--){
   seed=(Math.imul(seed,1664525)+1013904223)>>>0;
   const j=Math.floor(seed/4294967296*(i+1));
   [b[i],b[j]]=[b[j],b[i]];
 }
 return b;
}
let section;
const totals={history:0,math:0,reading:0};
const prompts=lang.map(()=>new Set());
function group(subject,key,title){
 section={subject,id:'practice-'+subject+'-'+key,title:t(title),lessons:[]};
 index.sections.push(section);
}
const files=[];
function unit(title,questions,meta={}){
 const {subject}=section;
 const id=section.id+'-'+(section.lessons.length+1);
 const rows=questions.map(({prompt,choices,explanation,context},j)=>{
  const n=++totals[subject];
  const order=shuffled([0,1,2,3],Math.imul(n,2654435761));
  const options=order.map(i=>choices[i]);
  for(const [i,l] of lang.entries()){
   for(const v of [prompt,explanation,title,...options,...(context?[context.body,context.title]:[])])
    assert(v?.[l]?.trim()&&!v[l].includes('undefined'),id+' '+l+' '+JSON.stringify(v));
   assert.equal(new Set(options.map(x=>x[l].trim().toLowerCase())).size,4,id+' '+prompt[l]);
   assert(!prompts[i].has(prompt[l]),prompt[l]);prompts[i].add(prompt[l]);
  }
  return {id:id+'-q'+(j+1),subject,prompt,options,correctIndex:order.indexOf(0),explanation,context};
 });
 assert.equal(rows.length,meta.historyTopic?2:section.id.startsWith("practice-history-source")?12:5);
 if(meta.historyTopic)meta.contextIds=rows.map(row=>row.id);
 section.lessons.push({id,title,ids:rows.map(r=>r.id),...meta});
 files.push([id,rows]);
}

const facts=`Археология|Археология|Archaeology
Археолог|Археолог|Archaeologist;исследователь поселений по раскопкам|қоныстарды қазба арқылы зерттейтін маман|researcher who excavates settlements
Культурный слой|Мәдени қабат|Cultural layer;толща отложений со следами жизни людей|адам тіршілігінің іздері бар шөгінді қабаты|deposit containing traces of human activity
Скребок|Қырғыш|Scraper;орудие для обработки шкур|тері өңдейтін құрал|tool for treating hides
Очаг|Ошақ|Hearth;место разведения огня в жилище|баспанада от жағатын орын|place for a fire inside a dwelling
Шлак|Қож|Slag;отход плавки руды|кен балқытудан қалған қалдық|waste left by ore smelting

Материалы и технологии|Материалдар мен технологиялар|Materials and technology
Микролит|Микролит|Microlith;миниатюрная каменная вставка в составное орудие|құрама құралға салынатын ұсақ тас|small stone insert in a composite tool
Керамика|Керамика|Ceramics;изделия из обожжённой глины|күйдірілген саздан жасалған бұйымдар|objects made of fired clay
Бронза|Қола|Bronze;сплав меди с оловом|мыс пен қалайы қорытпасы|alloy of copper and tin
Литейная форма|Құю қалыбы|Casting mould;приспособление для придания расплаву очертаний предмета|балқымаға бұйымның пішінін беретін жабдық|device that shapes molten metal
Сверление|Бұрғылау|Drilling;получение отверстия вращением инструмента|құралды айналдырып тесік жасау|making a hole by rotating a tool

Периоды древности|Ежелгі дәуір кезеңдері|Ancient periods
Палеолит|Палеолит|Palaeolithic;древний каменный век|ежелгі тас ғасыры|Old Stone Age
Мезолит|Мезолит|Mesolithic;средний каменный век|орта тас ғасыры|Middle Stone Age
Неолит|Неолит|Neolithic;новый каменный век|жаңа тас ғасыры|New Stone Age
Энеолит|Энеолит|Eneolithic;медно-каменный век|мыс-тас ғасыры|Copper Stone Age
Бронзовый век|Қола дәуірі|Bronze Age;эпоха после энеолита до железного века|энеолиттен кейінгі, темір дәуіріне дейінгі кезең|period between the Copper Stone Age and Iron Age

Степное хозяйство|Дала шаруашылығы|Steppe economy
Жайлау|Жайлау|Jailau;летнее пастбище скотоводов|малшылардың жазғы жайылымы|summer pasture
Кыстау|Қыстау|Qystau;защищённое место зимовки|қыста паналайтын ықтасын мекен|sheltered winter quarters
Собирательство|Терімшілік|Gathering;сбор дикорастущих плодов|жабайы жемістерді жинау|collecting wild fruit
Орошение|Суару|Irrigation;подведение воды к полям по каналам|егістікке арнамен су жеткізу|supplying fields with water through channels
Караван|Керуен|Caravan;группа путников с вьючными животными|жүк артқан көліктері бар жолаушылар тобы|group of travellers with pack animals

Древние памятники|Ежелгі ескерткіштер|Ancient sites
Ботай|Ботай|Botai;энеолитическое поселение на севере Казахстана|Қазақстанның солтүстігіндегі энеолит қонысы|Eneolithic settlement in northern Kazakhstan
Иссык|Есік|Issyk;курган Жетысу с находкой Золотого человека|Алтын адам табылған Жетісу қорғаны|Zhetysu burial mound where the Golden Man was found
Тасмола|Тасмола|Tasmola;культура с курганами с каменными «усами»|мұртты обаларымен белгілі мәдениет|culture known for mounds with stone whiskers
Берель|Берел|Berel;алтайские курганы с замёрзшими погребениями коней|жылқы жерленген тоң басқан Алтай обалары|Altai mounds with frozen horse burials
Бегазы-Дандыбай|Беғазы-Дәндібай|Begazy-Dandybai;культура поздней бронзы Сарыарки|Сарыарқаның кейінгі қола мәдениеті|Late Bronze Age culture of Saryarka

Племена и территории|Тайпалар мен аумақтар|Tribes and territories
Усуни|Үйсіндер|Wusun;объединение в Жетысу в долине Или|Жетісудағы Іле аңғарындағы бірлестік|union in the Ili valley of Zhetysu
Кангюи|Қаңлылар|Kangju;государство на среднем течении Сырдарьи|Сырдарияның орта ағысындағы мемлекет|state on the middle Syr Darya
Сарматы|Сарматтар|Sarmatians;племена западного Казахстана, известные античным авторам|антикалық авторлар жазған Батыс Қазақстан тайпалары|tribes of western Kazakhstan described by classical authors
Хунну|Ғұндар|Xiongnu;держава во главе с шаньюем Модэ|Мөде шаньюй басқарған держава|empire ruled by Modu Chanyu
Тиграхауда|Тиграхауда|Tigraxauda;группа саков в остроконечных головных уборах|шошақ бөрік киген сақтар тобы|Saka group known for pointed caps

Люди и источники|Тұлғалар мен деректер|People and sources
Геродот|Геродот|Herodotus;греческий автор рассказа о походе Кира против массагетов|Кирдің массагеттерге жорығын жазған грек авторы|Greek author who recounted the campaign against the Massagetae
Сыма Цянь|Сыма Цянь|Sima Qian;китайский историк, писавший о хунну|ғұндар туралы жазған қытай тарихшысы|Chinese historian who wrote about the Xiongnu
Томирис|Тұмар|Tomyris;царица массагетов в античном рассказе|антикалық әңгімедегі массагет патшайымы|queen of the Massagetae in the classical account
Кир II|II Кир|Cyrus II;персидский царь, выступивший против массагетов|массагеттерге қарсы жорық жасаған парсы патшасы|Persian king who marched against the Massagetae
Алькей Маргулан|Әлкей Марғұлан|Alkey Margulan;казахстанский исследователь бронзового века Сарыарки|Сарыарқаның қола дәуірін зерттеген қазақстандық ғалым|Kazakh scholar of Bronze Age Saryarka

Казахское ханство|Қазақ хандығы|Kazakh Khanate
Керей и Жанибек|Керей мен Жәнібек|Kerei and Zhanibek;основатели Казахского ханства|Қазақ хандығының негізін қалаушылар|founders of the Kazakh Khanate
Касым-хан|Қасым хан|Kassym Khan;правитель, с которым связан «Қасқа жол»|«Қасқа жол» заңдарымен белгілі билеуші|ruler associated with the Bright Path code
Тауке-хан|Тәуке хан|Tauke Khan;правитель, с которым связывают «Жеті жарғы»|«Жеті жарғы» қабылданған кездегі билеуші|ruler associated with the Seven Charters
Жангир-хан|Жәңгір хан|Zhangir Khan;предводитель казахского отряда при Орбулаке|Орбұлақта қазақ жасағын басқарған қолбасшы|leader of the Kazakh force at Orbulak
Кенесары Касымов|Кенесары Қасымұлы|Kenesary Kasymuly;руководитель восстания 1837–1847 годов|1837–1847 жылдардағы көтеріліс басшысы|leader of the uprising of 1837–1847

Даты и события|Даталар мен оқиғалар|Dates and events
1643;Орбулакская битва|Орбұлақ шайқасы|Battle of Orbulak
1723;начало «Ақтабан шұбырынды»|«Ақтабан шұбырындының» басталуы|beginning of the Great Disaster
1837;начало восстания Кенесары|Кенесары көтерілісінің басталуы|start of Kenesary’s uprising
1916;указ о привлечении населения к тыловым работам|халықты тыл жұмысына алу туралы жарлық|decree on recruitment for rear labour
1917;решение об автономии Алаш|Алаш автономиясы туралы шешім|decision on Alash autonomy

Общество и наука|Қоғам және ғылым|Society and science
Абай Кунанбаев|Абай Құнанбайұлы|Abai Kunanbaiuly;автор «Слов назидания»|«Қара сөздердің» авторы|author of the Book of Words
Ибрай Алтынсарин|Ыбырай Алтынсарин|Ybyrai Altynsarin;просветитель, открывший школу в Тургае в 1864 году|1864 жылы Торғайда мектеп ашқан ағартушы|educator who opened a school in Turgai in 1864
Алихан Букейханов|Әлихан Бөкейхан|Alikhan Bokeikhan;председатель совета Алаш-Орда|Алашорда кеңесінің төрағасы|chairman of the Alash Orda council
Юрий Гагарин|Юрий Гагарин|Yuri Gagarin;первый космонавт, стартовавший на «Востоке-1»|«Восток-1» кемесімен ұшқан тұңғыш ғарышкер|first human in space aboard Vostok 1
Модэ|Мөде|Modu;шаньюй, объединивший племена хунну|ғұн тайпаларын біріктірген шаньюй|chanyu who united Xiongnu tribes

Путь к суверенитету|Егемендікке жол|Road to sovereignty
04.10.1957;запуск первого искусственного спутника Земли|Жердің алғашқы жасанды серігінің ұшырылуы|launch of the first artificial Earth satellite
12.04.1961;первый полёт человека в космос|адамның ғарышқа алғаш ұшуы|first human spaceflight
28.02.1989;создание движения «Невада–Семей»|«Невада–Семей» қозғалысының құрылуы|creation of the Nevada–Semey movement
25.10.1990;принятие Декларации о государственном суверенитете|Мемлекеттік егемендік туралы декларацияның қабылдануы|adoption of the Declaration of State Sovereignty
29.08.1991;закрытие Семипалатинского полигона|Семей полигонының жабылуы|closure of the Semipalatinsk test site

Независимость|Тәуелсіздік|Independence
16.12.1991;принятие закона о независимости Казахстана|Қазақстанның тәуелсіздігі туралы заңның қабылдануы|adoption of Kazakhstan’s independence law
02.03.1992;вступление Казахстана в ООН|Қазақстанның БҰҰ-ға кіруі|Kazakhstan joining the UN
28.01.1993;принятие первой Конституции независимого Казахстана|тәуелсіз Қазақстанның алғашқы Конституциясының қабылдануы|adoption of independent Kazakhstan’s first Constitution
15.11.1993;введение тенге в обращение|теңгенің айналымға енгізілуі|introduction of the tenge
30.08.1995;принятие Конституции на всенародном референдуме|Конституцияның бүкілхалықтық референдумда қабылдануы|adoption of the Constitution by popular referendum`.split('\n\n').map(block=>{
 const [label,...rows]=block.split('\n');
 return {label:t(label),pairs:rows.map(row=>row.split(';').map(x=>x.includes('|')?t(x):tr(()=>x)))};
});
assert.equal(facts.length,12);
const modes=['Узнайте по описанию|Сипаттамадан табу|Identify by description','Значение и роль|Мағынасы мен рөлі|Meaning and role','Парные связи|Жұптық байланыстар|Paired connections','Проверка соответствий|Сәйкестікті тексеру|Checking matches'];
for(const [mode,label] of modes.entries()){
 group('history',mode+1,label);
 for(const [g,{label,pairs}] of facts.entries()){
   unit(label,seq(5).map(i=>{
     const [a,b,c,d,e]=[pairs[i],...shuffled(pairs.filter((_,k)=>k!==i),g*119+i*641+mode*877)];
     const pair=(p,q=p)=>tr((_,l)=>p[0][l]+' — '+q[1][l]);
     const join=(p,q,f)=>tr((_,l)=>p[f][l]+' / '+q[f][l]);
     const hint=(s,x)=>tr((_,l)=>t(s)[l]+' «'+x[l]+'»');
     const why=(...list)=>tr((_,l)=>list.map(p=>pair(p)[l]).join('. ')+'.');
     switch(mode){
       case 0:return {prompt:hint('Выберите соответствие описанию|Сипаттамаға сәйкес жауапты табыңыз|Identify the match',a[1]),choices:[a,b,c,d].map(p=>p[0]),explanation:why(a)};
       case 1:return {prompt:hint('Что следует указать в карточке|Карточкаға қай мәлімет сәйкес келеді|Which detail belongs on the card',a[0]),choices:[a,b,c,e].map(p=>p[1]),explanation:why(a)};
       case 2:return {prompt:hint('Сохраните порядок двух описаний|Екі сипаттаманың ретін сақтаңыз|Match both descriptions in order',join(a,b,1)),choices:[join(a,b,0),join(b,a,0),join(a,c,0),join(d,b,0)],explanation:why(a,b)};
       case 3:return {prompt:hint('Для выставки подготовили четыре подписи. В какой допущена ошибка? Раздел|Көрмеге төрт жазба дайындалды. Қате жазбаны табыңыз. Бөлім|Which of four exhibit labels is incorrect? Section',tr((_,l)=>label[l]+' · '+(i+1))),choices:[pair(a,b),pair(c),pair(d),pair(e)],explanation:why(a,b)};
     }
   }));
 }
}

// Each skill supplies the operands, a worked calculation and an independently evaluated answer.
const domains=['Числа и покупки|Сандар мен сатып алу|Numbers and shopping','Данные и шансы|Деректер мен мүмкіндік|Data and chance','Движение и зависимости|Қозғалыс пен тәуелділік|Motion and relationships','Геометрия и измерения|Геометрия және өлшеу|Geometry and measurement'];
const methods={
43:'Длина окружности равна 2πr.|Шеңбер ұзындығы 2πr болады.|Circumference is 2πr.',
45:'В худшем случае сначала выпадут все жёлтые и зелёные фишки.|Ең қолайсыз жағдайда алдымен барлық сары және жасыл фишка шығады.|In the worst case all yellow and green tokens are drawn first.',
48:'Сложите доли заказа за час и возьмите обратную величину.|Бір сағатта орындалатын үлестерді қосып, кері шаманы табыңыз.|Add the hourly rates and take the reciprocal.',
49:'Снимите окрашенный слой с обеих сторон каждого измерения.|Әр өлшемнің екі жағынан боялған қабатты алып тастаңыз.|Remove one painted layer from each end of each dimension.',
2:'В литре 1000 мл.|Бір литрде 1000 мл бар.|One litre is 1000 ml.',
3:'Сначала найдите одну долю.|Алдымен бір бөлікті табыңыз.|Find one share first.',
5:'После скидки осталось 80% цены.|Жеңілдіктен соң бағаның 80%-ы қалды.|The reduced price is 80% of the original.',
6:'Второе изменение примените к новой цене.|Екінші өзгерісті жаңа бағаға қолданыңыз.|Apply the second change to the new price.',
7:'Для последнего гостя нужен ещё один стол.|Соңғы қонаққа тағы бір үстел керек.|One remaining guest needs another table.',
8:'В каждой полной тройке одна ручка бесплатна.|Әр толық үштікте бір қалам тегін.|One pen in every complete group of three is free.',
9:'Прибавив обратно расход в кг, получим две трети запаса.|Килограммен берілген шығынды қайта қоссақ, қордың үштен екісі шығады.|Adding back the amount in kg gives two thirds of the stock.',
11:'Из максимума вычтите минимум.|Ең үлкен мәннен ең кішісін азайтыңыз.|Subtract the minimum from the maximum.',
15:'Умножьте среднее на число результатов и вычтите известные.|Орташа мәнді нәтиже санына көбейтіп, белгілі ұпайларды азайтыңыз.|Multiply the mean by the count, then subtract the known scores.',
16:'В каждой паре перестановка участников ничего не меняет.|Жұптағы екі адамның орнын ауыстыру жаңа жұп бермейді.|Each pair is counted twice before dividing.',
17:'Умножьте долю остальных на 360°.|Қалғандарының үлесін 360°-қа көбейтіңіз.|Multiply the remaining share by 360°.',
18:'В сумме двух групп общие участники учтены дважды.|Екі топтың қосындысында ортақ балалар екі рет саналған.|Adding group sizes counts the overlap twice.',
19:'После назначения капитана кандидатов на одного меньше.|Капитан таңдалған соң бір үміткер кемиді.|After choosing a captain one fewer candidate remains.',
24:'От первого до шестого ряда пять прибавлений.|Бірінші қатардан алтыншыға дейін бес қадам бар.|There are five increases from row one to row six.',
25:'При встречном движении скорости складывают.|Қарама-қарсы қозғалыста жылдамдықтар қосылады.|Add the speeds to get the closing speed.',
26:'При погоне скорости вычитают.|Қуып жету үшін жылдамдықтар айырмасын алыңыз.|The relative speed is the difference.',
27:'Общее число насосо-часов сохраняется.|Сорғы саны мен уақыттың көбейтіндісі тұрақты.|The total number of pump-hours stays constant.',
28:'Разницу фиксированных платежей разделите на экономию с детали.|Тұрақты төлем айырмасын бір бөлшектен үнемделетін сомаға бөліңіз.|Divide the difference in fees by the saving per part.',
29:'Для равных расстояний средняя скорость равна 2uv/(u+v).|Бірдей қашықтықтар үшін орташа жылдамдық 2uv/(u+v).|For equal distances the mean speed is 2uv/(u+v).',
32:'У куба 12 рёбер.|Текшенің 12 қыры бар.|A cube has 12 edges.',
34:'Один кубический дециметр равен литру.|Бір текше дециметр бір литрге тең.|One cubic decimetre equals one litre.',
36:'На каждом метре умещаются две плитки.|Бір метрге екі тақта сыяды.|Two tile edges fit in one metre.',
37:'Стороны и диагональ образуют треугольник с отношением 3 : 4 : 5.|Қабырғалар мен диагональ қатынасы 3 : 4 : 5 болатын үшбұрыш құрайды.|The sides and diagonal form a scaled 3 : 4 : 5 triangle.',
38:'С каждой стороны добавляется по метру. Найдите разность площадей.|Әр жақтан бір метр қосылады. Аудандар айырмасын табыңыз.|Add one metre on each side and subtract the inner area.'
};
function problems(n,applied=true){
 const a=n+4,b=n%4+3,c=2*a+1,m=100*a,r=5*(n%5+1),k=a*b;
 const list=[];
 function add(s,ans,calc,wrong=[]){
   assert(Number.isSafeInteger(ans)&&ans>0,s);
   const evalStack=[];
   for(const term of calc.split(' ')){
     if(!['+','-','*','/'].includes(term)){evalStack.push(+term);continue;}
     const y=evalStack.pop(),x=evalStack.pop();
     evalStack.push({'+':x+y,'-':x-y,'*':x*y,'/':x/y}[term]);
   }
   assert.deepEqual(evalStack,[ans],s);
   const stack=[];
   for(const part of calc.split(' ')){
     const op={'+':'+','-':'−','*':'×','/':'÷'}[part];
     if(!op)stack.push(part);
     else{const y=stack.pop();stack.push('('+stack.pop()+' '+op+' '+y+')');}
   }
   const step=Math.max(1,Math.round(ans/10));
   const opts=[...new Set([ans,...wrong,ans+step,ans-step,ans+2*step,ans-2*step,ans+1].filter(x=>Number.isSafeInteger(x)&&x>0))].slice(0,4);
   assert.equal(opts.length,4);
   const skill=list.length;
   const explanation=tr((i,l)=>{
     if(skill===41)return t('Дважды встречается только число|Екі рет кездесетін жалғыз сан|The only value occurring twice is')[l]+' '+ans+'.';
     if(skill===10)return t('Середина упорядоченного ряда|Реттелген қатардың ортасы|Middle of the ordered list')[l]+' · '+[a-2,a-1,'['+a+']',a+3,a+7].join(', ');
     const method=methods[skill];
     return (method?t(method)[l]+' ':'')+stack[0].slice(1,-1)+' = '+ans+'.';
   });
   list.push({prompt:t(s),choices:opts.map(v=>tr(()=>String(v))),explanation});
 }
 add(`В ${a} коробках по ${b} чашек. Раздали ${n} чашек. Сколько осталось?|Әрқайсысында ${b} кеседен ${a} қорап бар. ${n} кесені таратты. Қанша қалды?|There are ${a} boxes of ${b} cups. After giving away ${n} cups, how many remain?`,k-n,`${a} ${b} * ${n} -`,[k,k+n,a+b]);
 add(`Цена билета ${m} ₸. Скидка ${r}%. Сколько тенге сэкономит покупатель?|Билет ${m} ₸ тұрады. Жеңілдік ${r}%. Сатып алушы қанша теңге үнемдейді?|A ticket costs ${m} tenge. How many tenge does a ${r}% discount save?`,a*r,`${m} ${r} * 100 /`,[m-a*r,m-r]);
 add(`В бидоне ${a} л молока. Сколько порций по 250 мл получится?|Ыдыста ${a} л сүт бар. 250 мл-ден неше үлес шығады?|How many 250 ml servings fit in ${a} litres of milk?`,4*a,`${a} 1000 * 250 /`,[2*a,5*a,10*a]);
 add(`Разделите ${a*5} жетонов в отношении 2 к 3. Сколько в меньшей части?|${a*5} жетонды 2 мен 3 қатынасында бөліңіз. Кіші бөлікте қанша жетон бар?|Split ${a*5} tokens in the ratio 2 to 3. How many are in the smaller share?`,a*2,`${a*5} 2 3 + / 2 *`,[3*a,a,4*a]);
 add(`Сколько минут длится запись длиной ${a} ч ${b} мин?|${a} сағ ${b} мин жазба неше минутқа созылады?|Convert ${a} hours and ${b} minutes of footage to minutes.`,60*a+b,`${a} 60 * ${b} +`,[a*100+b,60*a,60*(a+b)]);
 add(`Заплатили ${m*4} ₸ после скидки 20%. Какова старая цена в тенге?|20% жеңілдіктен кейін ${m*4} ₸ төледі. Бастапқы бағасы неше теңге?|An item costs ${m*4} tenge after a 20% reduction. Find its original price in tenge.`,m*5,`${4*m} 100 * 80 /`,[m*4.8,m*3.2,m*6]);
 add(`Куртка стоила ${m*10} ₸. Цену подняли на 10%, затем снизили на 10%. Сколько тенге она стоит теперь?|Күрте ${m*10} ₸ тұрды. Баға 10% өсіп, кейін 10% төмендеді. Қазіргі бағасы неше теңге?|A jacket at ${m*10} tenge goes up 10% then down 10%. Find the final price in tenge.`,99*a*10,`${m*10} 110 * 100 / 90 * 100 /`,[m*10,m*9,m*11]);
 add(`Для ${k+1} гостей ставят столы на ${b} мест. Сколько столов нужно как минимум?|${k+1} қонаққа ${b} орындық үстелдер қойылады. Ең аз неше үстел керек?|Tables seat ${b} each. What is the minimum number for ${k+1} guests?`,a+1,`${k} ${b} / 1 +`,[a,a-1,a+b]);
 add(`Каждая третья из ${3*a+2} одинаковых ручек бесплатна. Ручка стоит ${100*b} ₸. Сколько тенге заплатят?|${3*a+2} бірдей қаламның әр үшіншісі тегін. Біреуі ${100*b} ₸. Неше теңге төлейді?|Every third pen is free. What is the bill in tenge for ${3*a+2} pens priced at ${100*b} each?`,(2*a+2)*100*b,`${3*a+2} ${a} - ${100*b} *`,[k*200,(3*a+2)*100*b]);
 add(`После расхода трети запаса и ещё ${b} кг осталось ${2*a-b} кг. Сколько кг было?|Қордың үштен бірін және тағы ${b} кг жұмсаған соң ${2*a-b} кг қалды. Басында неше кг болды?|After using one third of a stock and another ${b} kg, ${2*a-b} kg remain. How many kg were there?`,3*a,`${2*a-b} ${b} + 3 * 2 /`,[2*a,6*a,3*a+b]);
 add(`Найдите медиану ряда ${a+3}, ${a-2}, ${a}, ${a+7}, ${a-1}.|${a+3}, ${a-2}, ${a}, ${a+7}, ${a-1} қатарының медианасын табыңыз.|Find the median of ${a+3}, ${a-2}, ${a}, ${a+7}, ${a-1}.`,a,`${a-2} 2 +`,[a-1,a+3,a+7]);
 add(`Размах температур за три дня: ${a}°, −${b}°, 2°. Найдите его в градусах.|Үш күндегі температура ${a}°, −${b}°, 2°. Өзгеріс ауқымын градуспен табыңыз.|Temperatures were ${a}°, −${b}° and 2°. Find the range in degrees.`,a+b,`${a} -${b} -`,[a-2,a,2+b]);
 add(`Число посетителей за три дня: ${a}, ${a+2}, ${a+7}. Найдите среднее за день.|Үш күнде ${a}, ${a+2}, ${a+7} адам келді. Күніне орташа неше адам келген?|Daily visitor counts were ${a}, ${a+2}, ${a+7}. Find the daily mean.`,a+3,`${a} ${a+2} + ${a+7} + 3 /`,[a+2,3*a+9,a+4]);
 add(`Из 100 билетов ${c} выигрышных. Вероятность проигрыша в процентах при случайном выборе?|100 билеттің ${c} билеті ұтысты. Кездейсоқ алған билет ұтпау ықтималдығы неше пайыз?|Of 100 tickets, ${c} win. What is the percentage chance of drawing a losing ticket at random?`,100-c,`100 ${c} -`,[c,100,50]);
 add(`Выбирают один из ${a} маршрутов и одно из ${b} времён отправления. Все сочетания доступны. Сколько вариантов?|${a} бағыттың бірін және ${b} уақыттың бірін таңдайды. Барлық үйлесім мүмкін. Неше нұсқа бар?|Choose one of ${a} routes and one of ${b} departure times. How many combinations are possible?`,k,`${a} ${b} *`,[a+b,k-a,k-b]);
 add(`Среднее четырёх оценок равно ${a+2}. Три оценки — ${a}, ${a+1}, ${a+2}. Найдите четвёртую.|Төрт ұпайдың орташа мәні ${a+2}. Үшеуі ${a}, ${a+1}, ${a+2}. Төртіншісін табыңыз.|Four scores average ${a+2}. Three are ${a}, ${a+1}, ${a+2}. Find the fourth.`,a+5,`${a+2} 4 * ${a} - ${a+1} - ${a+2} -`,[a+3,a+4,a+2]);
 add(`Сколько разных пар можно составить из ${a} участников без учёта порядка?|${a} қатысушыдан ретін ескермей неше түрлі жұп құруға болады?|How many unordered pairs can be formed from ${a} participants?`,a*(a-1)/2,`${a} ${a-1} * 2 /`,[a*(a-1),a*a,a*(a+1)/2]);
 add(`В группе ${a*5} человек. ${a*2} выбрали шахматы, остальные — го. Сколько градусов занимает сектор го на круговой диаграмме?|${a*5} адамның ${a*2} адамы шахматты, қалғаны го ойынын таңдады. Дөңгелек диаграммадағы го секторы неше градус?|Of ${a*5} players, ${a*2} chose chess and the rest chose Go. How many degrees represent Go on a pie chart?`,216,`${a*5} ${2*a} - 360 * ${5*a} /`,[144,60,180]);
 add(`Из ${4*a} детей ${2*a} ходят на хор, ${3*a} на танцы, ${b} не ходят никуда. Сколько посещают оба кружка?|${4*a} баланың ${2*a} баласы хорға, ${3*a} баласы биге қатысады, ${b} бала ешқайсысына бармайды. Екеуіне де неше бала қатысады?|Of ${4*a} children, ${2*a} sing, ${3*a} dance and ${b} do neither. How many do both?`,a+b,`${2*a} ${3*a} + ${4*a} ${b} - -`,[a,2*a-b,a-b]);
 add(`Из ${a} учеников выбирают капитана и заместителя. Одному ученику нельзя совмещать роли. Сколько назначений возможно?|${a} оқушыдан капитан мен орынбасар сайланады. Бір адам екі қызмет атқармайды. Неше таңдау бар?|A captain and a different deputy are chosen from ${a} pupils. How many assignments are possible?`,a*(a-1),`${a} ${a-1} *`,[a*(a-1)/2,a*a,a+a]);

 add(`Поезд движется со скоростью ${a*5} км/ч. Сколько км он проедет за ${b} ч?|Пойыздың жылдамдығы ${a*5} км/сағ. ${b} сағатта неше км жүреді?|A train travels at ${a*5} km/h for ${b} hours. Find the distance in km.`,5*k,`${5*a} ${b} *`,[a*5+b,5*k-5*a]);
 add(`Тариф такси — ${b*100} ₸ за посадку и 90 ₸ за км. Сколько тенге стоит поездка на ${a} км?|Таксиге отыру ${b*100} ₸, әр км 90 ₸. ${a} км жолға неше теңге төленеді?|A taxi charges ${b*100} tenge plus 90 per km. Find the fare in tenge for ${a} km.`,b*100+90*a,`${b*100} ${a} 90 * +`,[90*a,b*100+100*a]);
 add(`Кран подаёт ${b} л в минуту. За сколько минут наберётся ${k} л?|Кран минутына ${b} л су береді. ${k} л су неше минутта жиналады?|A tap delivers ${b} litres per minute. How many minutes to collect ${k} litres?`,a,`${k} ${b} /`,[k-b,k+b,k*b]);
 add(`На карте 1 см соответствует ${b} км. Найдите расстояние в км для отрезка ${c} см.|Картада 1 см-ге ${b} км сәйкес. ${c} см кесінді неше км көрсетеді?|On a map 1 cm represents ${b} km. What distance in km does ${c} cm represent?`,b*c,`${b} ${c} *`,[c+b,c*b*10]);
 add(`Первый ряд содержит ${a} кресел. В каждом следующем на ${b} больше. Сколько в шестом ряду?|Бірінші қатарда ${a} орын, әр келесі қатарда ${b} орын артық. Алтыншы қатарда неше орын бар?|Row one has ${a} seats. Each new row adds ${b} seats. How many are in row six?`,a+5*b,`${a} 5 ${b} * +`,[a+6*b,a+4*b]);
 add(`Два велосипедиста едут навстречу со скоростями ${a} и ${a+2} км/ч. Между ними ${(2*a+2)*b} км. Через сколько часов они встретятся?|Арасы ${(2*a+2)*b} км екі велосипедші бір-біріне қарай ${a} және ${a+2} км/сағ жылдамдықпен шықты. Неше сағатта кездеседі?|Cyclists start ${(2*a+2)*b} km apart and ride towards one another at ${a} and ${a+2} km/h. Find the meeting time in hours.`,b,`${(2*a+2)*b} ${a} ${a+2} + /`,[2*b,b+1,b+2]);
 add(`Пешеход впереди на ${k} км и идёт со скоростью 4 км/ч. Велосипедист едет следом со скоростью ${a+4} км/ч. Через сколько часов он догонит пешехода?|Жаяу адам ${k} км алда, жылдамдығы 4 км/сағ. Артынан ${a+4} км/сағ жылдамдықпен велосипедші шықты. Ол неше сағатта қуып жетеді?|A walker is ${k} km ahead at 4 km/h. A cyclist follows at ${a+4} km/h. How many hours to catch up?`,b,`${k} ${a+4} 4 - /`,[b+2,b*2,b+1]);
 add(`Четыре одинаковых насоса осушают бассейн за ${a*3} ч. За сколько часов справятся шесть таких насосов?|Төрт бірдей сорғы бассейнді ${a*3} сағатта босатады. Алты сорғы неше сағатта босатады?|Four identical pumps drain a pool in ${a*3} hours. How many hours would six need?`,a*2,`4 ${a*3} * 6 /`,[a*3,a*4,a]);
 add(`Первая мастерская берёт ${m} ₸ и 40 ₸ за деталь, вторая — ${m*2} ₸ и 20 ₸ за деталь. При каком количестве деталей цены равны?|Бірінші шеберхана ${m} ₸ және әр бөлшекке 40 ₸, екіншісі ${2*m} ₸ және әр бөлшекке 20 ₸ алады. Неше бөлшекте құны тең болады?|One workshop charges ${m} tenge plus 40 per part, another ${2*m} plus 20 per part. For how many parts are costs equal?`,5*a,`${2*m} ${m} - 40 20 - /`,[10*a,a,4*a]);
 add(`Катер прошёл одинаковые расстояния со скоростями ${3*a} и ${6*a} км/ч без остановок. Средняя скорость в км/ч?|Қайық бірдей қашықтықтарды аялдамай ${3*a} және ${6*a} км/сағ жылдамдықпен жүрді. Орташа жылдамдығы неше км/сағ?|A boat covers equal distances at ${3*a} and ${6*a} km/h without stopping. Find its average speed in km/h.`,4*a,`2 ${3*a} * ${6*a} * ${3*a} ${6*a} + /`,[4.5*a,5*a,3*a]);
 add(`Стороны прямоугольника ${a} и ${b} м. Вычислите периметр в метрах.|Тік төртбұрыштың қабырғалары ${a} және ${b} м. Периметрі неше метр?|Find the perimeter in metres of a ${a} m by ${b} m rectangle.`,2*(a+b),`${a} ${b} + 2 *`,[k,a+b,2*k]);
 add(`Основание треугольника ${2*a} см, высота к нему ${b} см. Площадь в см²?|Үшбұрыш табаны ${2*a} см, оған түсірілген биіктік ${b} см. Ауданы неше см²?|A triangle has base ${2*a} cm and corresponding height ${b} cm. Find its area in cm².`,k,`${2*a} ${b} * 2 /`,[2*k,2*a+b]);
 add(`Куб имеет ребро ${a} см. Чему равна сумма длин всех рёбер в см?|Текше қыры ${a} см. Барлық қырлар ұзындығының қосындысы неше см?|A cube has edge ${a} cm. What is the total edge length in cm?`,12*a,`12 ${a} *`,[6*a,8*a,4*a]);
 add(`Периметр квадрата ${4*a} м. Чему равна его площадь в м²?|Шаршы периметрі ${4*a} м. Ауданы неше м²?|A square has perimeter ${4*a} m. Find its area in m².`,a*a,`${4*a} 4 / ${4*a} 4 / *`,[a,4*a,2*a*a]);
 add(`Объём коробки размером ${a} × ${b} × 3 дм в литрах?|Өлшемдері ${a} × ${b} × 3 дм қораптың көлемі неше литр?|What is the capacity of a ${a} × ${b} × 3 dm box in litres?`,3*k,`${a} ${b} * 3 *`,[k,a+b+3,30*k]);
 add(`Забор окружает участок ${c} × ${a} м, кроме ворот шириной ${b} м. Сколько метров забора нужно?|${c} × ${a} м жерді қоршағанда ені ${b} м қақпаға орын қалдырады. Неше метр қоршау керек?|A fence encloses a ${c} by ${a} m plot except for a ${b} m gate. How many metres of fence are needed?`,2*(c+a)-b,`${c} ${a} + 2 * ${b} -`,[2*(c+a),c+a-b,c*a-b]);
 add(`Комнату ${a} × ${b} м покрывают квадратными плитками со стороной 50 см. Сколько плиток надо без запаса?|${a} × ${b} м бөлмеге қабырғасы 50 см шаршы тақташадан қорсыз неше дана керек?|How many square tiles of side 50 cm exactly cover a ${a} by ${b} m room?`,4*k,`${a} 2 * ${b} 2 * *`,[k,2*k,10*k]);
 add(`Прямоугольная площадка имеет стороны ${3*a} и ${4*a} м. Сколько метров по диагонали?|Тік төртбұрыш алаңның қабырғалары ${3*a} және ${4*a} м. Диагоналі неше метр?|Find the diagonal in metres of a rectangle with sides ${3*a} and ${4*a} m.`,5*a,`${a} 5 *`,[7*a,6*a,4*a]);
 add(`Вокруг клумбы ${c} × ${a} м снаружи проложили дорожку шириной 1 м с прямыми углами. Площадь дорожки в м²?|${c} × ${a} м гүлзардың сыртына ені 1 м тік бұрышты жол салынды. Жол ауданы неше м²?|A rectangular path 1 m wide surrounds a ${c} by ${a} m flower bed on the outside. Find the path area in m².`,2*(a+c)+4,`${c+2} ${a+2} * ${c} ${a} * -`,[2*(a+c),a*c,(c+2)*(a+2)]);
 add(`Бак с основанием ${a} × ${b} дм заполнен на 40% при высоте 10 дм. Сколько литров долить до 90%?|Табаны ${a} × ${b} дм, биіктігі 10 дм тікбұрышты бак 40% толы. 90% болу үшін неше литр қосу керек?|A rectangular tank with base ${a} × ${b} dm and height 10 dm is 40% full. How many litres must be added to reach 90%?`,5*k,`${a} ${b} * 10 * 90 40 - * 100 /`,[4*k,9*k,6*k]);
 if(!applied)return list;
 // Additional applied tasks, one complete 5A/3B/2C set per scenario.
 add(`Из ${a*12} фотографий четверть отобрали для печати. Сколько осталось за пределами подборки?|${a*12} фотосуреттің төрттен бірін басып шығаруға таңдады. Нешеуі таңдалмады?|One quarter of ${a*12} photos were selected for printing. How many were left out?`,a*9,`${a*12} ${a*12} 4 / -`,[3*a,6*a,8*a]);
 add(`Найдите моду ряда ${a}, ${a+3}, ${a+5}, ${a+3}, ${a+1}.|${a}, ${a+3}, ${a+5}, ${a+3}, ${a+1} қатарының модасын табыңыз.|Find the mode of ${a}, ${a+3}, ${a+5}, ${a+3}, ${a+1}.`,a+3,`${a} 3 +`,[a,a+5,a+1]);
 add(`Спортсмен пробежал ${a} кругов по 400 м. Сколько метров осталось до цели ${500*a} м?|Спортшы 400 метрлік жолды ${a} рет айналды. ${500*a} м межеге неше метр қалды?|A runner completes ${a} laps of 400 m. How many metres remain to reach ${500*a} m?`,m,`${500*a} ${a} 400 * -`,[a*400,a*500,100]);
 add(`Длина окружности равна ${6*a} см. Принимая π за 3, найдите радиус в см.|Шеңбер ұзындығы ${6*a} см. π мәнін 3 деп алып, радиусын см-мен табыңыз.|A circle measures ${6*a} cm around. Using 3 for π, find its radius in cm.`,a,`${6*a} 2 3 * /`,[2*a,3*a,6*a]);
 add(`Счёт на ${k*100} ₸ разделили поровну между ${b} друзьями. Сколько тенге сдачи получит один друг с 2000 ₸?|${b} дос ${k*100} ₸ шотты тең бөлісті. Бір досы 2000 ₸ берсе, неше теңге қайтарылады?|A bill of ${k*100} tenge is split equally among ${b} friends. How much change in tenge does one friend get from 2000?`,2000-m,`2000 ${k*100} ${b} / -`,[m,2000-100*b,2000-m+50]);
 add(`В мешке ${a} жёлтых, ${a+1} зелёных и ${a+2} красных фишек. Сколько нужно вынуть вслепую без возврата, чтобы точно получить красную?|Қапта ${a} сары, ${a+1} жасыл және ${a+2} қызыл фишка бар. Кемінде бір қызыл фишка шығуына кепіл болу үшін қарамай, кері салмай нешеуін алу керек?|A bag holds ${a} yellow, ${a+1} green and ${a+2} red tokens. What minimum number of blind draws without replacement guarantees a red token?`,2*a+2,`${a} ${a+1} + 1 +`,[a+2,2*a+1,3*a+3]);
 add(`У принтера запас ${a*70} листов. Он печатает ${a} страниц в минуту по одной странице на листе. После ${b*5} минут работы сколько листов осталось?|Принтерде ${a*70} парақ бар. Ол минутына ${a} бет басады, әр бетке бір парақ кетеді. ${b*5} минуттан соң неше парақ қалады?|A printer has ${a*70} sheets and prints ${a} single-sided pages per minute. How many sheets remain after ${b*5} minutes?`,a*(70-5*b),`${a*70} ${a} ${5*b} * -`,[a*5*b,a*70-b*5]);
 add(`Фотографию ${a} × ${b} см увеличили вдвое по обеим сторонам. На сколько см² увеличилась площадь?|Өлшемі ${a} × ${b} см фотосуреттің екі қабырғасын да екі есе үлкейтті. Аудан неше см²-ге артты?|Both dimensions of a ${a} by ${b} cm photo double. By how many cm² does its area increase?`,3*k,`${a*2} ${b*2} * ${k} -`,[4*k,k,2*k]);
 add(`Мастер выполняет заказ за ${a*3} ч, помощник за ${a*6} ч. За сколько часов они выполнят заказ вместе при постоянной производительности?|Шебер тапсырысты ${a*3} сағатта, көмекші ${a*6} сағатта орындайды. Жұмыс қарқыны тұрақты болса, екеуі бірге неше сағатта бітіреді?|A worker takes ${a*3} hours per order and an assistant takes ${a*6}. How many hours do they need working together at constant rates?`,2*a,`${3*a} ${6*a} * ${3*a} ${6*a} + /`,[a,3*a,4*a]);
 add(`Куб с ребром ${a} см покрасили снаружи и разрезали на кубики с ребром 1 см. Сколько кубиков совсем без краски?|Қыры ${a} см текшенің сыртын бояп, қыры 1 см текшелерге бөлді. Бояу тимеген текшелер нешеу?|A cube of side ${a} cm is painted outside and cut into 1 cm cubes. How many small cubes have no paint?`,(a-2)**3,`${a} 2 - ${a} 2 - * ${a} 2 - *`,[a**3,(a-1)**3,6*(a-2)**2]);
 return list;
}
const batches=seq(15).map(i=>problems(i+1));
for(const [d,name] of domains.entries()){
 group('math',d+1,name);
 for(let n=0;n<15;n++) for(let j=0;j<2;j++){
   const ix=j?[2,3,4,7,9]:[0,1,5,6,8];
   const no=n*2+j+1;
   unit(t('Практикум '+no+' · '+t(name).ru+'|'+t(name).kk+' · '+no+'-жаттығу|'+t(name).en+' · Set '+no),
     ix.map(i=>batches[(n+i*7)%15][d*10+i]),{levels:j?'AAABC':'AABBC',domains:String(d+1).repeat(5),skills:ix.map(i=>'math-'+(d*10+i))});
 }
}

const projects=`Тихая библиотека|Тыныш кітапхана|Quiet library
Читатели долго искали тихие места перед экзаменом.|Оқырмандар емтихан алдында тыныш орындарды ұзақ іздеді.|Readers spent a long time looking for quiet seats before exams.
план зала у входа|кіреберістегі зал сызбасы|a floor plan at the entrance
цветные метки на столах|үстелдегі түрлі түсті белгілер|colour markers on tables
поиски дольше пяти минут|бес минуттан ұзақ іздеу|searches lasting over five minutes
Начались каникулы, и свободных мест стало больше.|Демалыс басталып, бос орын көбейді.|The holidays began and more seats became available.
загруженность зала|залдың толуы|room occupancy

Школьная теплица|Мектеп жылыжайы|School greenhouse
Дежурные иногда поливали одни и те же грядки дважды.|Кезекшілер кейде бір жүйекті екі рет суаратын.|Monitors sometimes watered the same beds twice.
журнал у двери|есік жанындағы журнал|a log by the door
поворотные таблички у грядок|жүйек жанындағы бұрылмалы тақтайшалар|rotating signs beside the beds
повторные поливы|қайта суару|duplicate watering rounds
Два класса уехали на практику, смен стало меньше.|Екі сынып тәжірибеге кетіп, ауысым азайды.|Two classes left for fieldwork, reducing the number of shifts.
число смен|ауысым саны|number of shifts

Маршрут у реки|Өзен бойындағы бағыт|Riverside trail
На развилке гости часто сворачивали к старому мосту по ошибке.|Қонақтар жол айрығында ескі көпірге жиі қате бұрылатын.|Visitors often took the wrong turn towards the old bridge.
карта у старта|бастапқы нүктедегі карта|a map at the start
стрелки на развилке|жол айрығындағы бағыттауыштар|arrows at the fork
неверные повороты|қате бұрылыстар|wrong turns
В выходные на развилке появился экскурсовод.|Демалыс күндері жол айрығында экскурсия жетекшісі тұрды.|A guide started helping visitors at the fork on weekends.
присутствие экскурсовода|жетекшінің болуы|presence of a guide

Обмен книгами|Кітап алмасу|Book exchange
Взрослые романы попадали на полку детских сказок.|Ересектерге арналған романдар балалар ертегілерінің сөресіне түсіп жүрді.|Novels for adults ended up on the shelf for children's stories.
наклейки на полках|сөрелердегі жапсырмалар|shelf labels
корзины с образцами книг|кітап үлгілері бар себеттер|baskets with sample books
ошибки сортировки|сұрыптау қателері|sorting mistakes
На этот раз почти все книги принесли уже разобранными по жанрам.|Бұл жолы кітаптардың көбі жанр бойынша бөлініп келді.|This time most donations arrived sorted by genre.
предварительная сортировка|алдын ала сұрыптау|advance sorting

Городской каток|Қалалық мұз айдыны|Town ice rink
Новички возвращали коньки на стойку выдачи и задерживали очередь.|Жаңадан келгендер конькиді беру орнына қайтарып, кезекті бөгеді.|Beginners returned skates to the collection desk and held up the queue.
объявление по громкой связи|дауыс зорайтқыштағы хабарландыру|a loudspeaker announcement
отдельная дорожка для возврата|қайтаруға арналған бөлек жол|a separate return lane
возвраты не на ту стойку|қате орынға қайтару|returns to the wrong desk
Вторая группа состояла в основном из постоянных посетителей.|Екінші топта тұрақты келушілер басым болды.|Most members of the second group were regular visitors.
опыт посетителей|келушілер тәжірибесі|visitor experience

Радиостудия|Радиостудия|Radio studio
Во время записи ведущие иногда начинали говорить одновременно.|Жазба кезінде жүргізушілер кейде бір мезгілде сөйлей бастайтын.|Presenters sometimes started speaking at the same time during recording.
порядок имён на бумаге|қағаздағы есімдер реті|a printed speaking order
световой сигнал|жарық белгісі|a light signal
наложения голосов|дауыстардың қабаттасуы|overlapping voices
В новых выпусках было меньше ведущих.|Жаңа шығарылымдарда жүргізуші саны азайды.|The new episodes featured fewer presenters.
число ведущих|жүргізушілер саны|number of presenters

Мастерская ремонта|Жөндеу шеберханасы|Repair workshop
После занятия отвёртки оставляли на чужих столах.|Сабақтан кейін бұрауыштарды өзге үстелге қалдырып жүрді.|After class screwdrivers were often left on the wrong workbench.
номера на ящиках|жәшік нөмірлері|numbered drawers
одинаковые метки на столе и инструменте|үстел мен құралдағы бірдей таңбалар|matching marks on tools and benches
ошибки возврата инструмента|құралды қайтару қателері|misplaced tools
Преподаватель начал проверять столы перед уходом каждой группы.|Мұғалім әр топ кетпес бұрын үстелдерді тексере бастады.|The teacher began checking benches before each group left.
контроль преподавателя|мұғалім бақылауы|teacher supervision

Выставка фотографий|Фотокөрме|Photo exhibition
При голосовании зрители путали номера соседних работ.|Дауыс бергенде көрермендер қатар тұрған жұмыстардың нөмірлерін шатастырды.|Voters confused the numbers of neighbouring photographs.
список у выхода|шығаберістегі тізім|a list by the exit
миниатюры на бюллетене|бюллетеньдегі шағын суреттер|thumbnails on the ballot
исправления номера в бюллетене|бюллетеньдегі нөмірді түзету|corrected ballot numbers
Часть снимков отправили на другую выставку, и выбор сократился.|Кей суреттер басқа көрмеге жіберіліп, таңдау азайды.|Some pictures went to another exhibition, leaving fewer choices.
число снимков|суреттер саны|number of photographs

Театр теней|Көлеңке театры|Shadow theatre
Актёры за ширмой опаздывали с выходом фигурок.|Шымылдық артындағы актерлер кейіпкерді уақытында шығара алмай жүрді.|Performers behind the screen were late moving puppets into view.
устная команда|ауызша бұйрық|a spoken cue
метки в музыкальной записи|музыка жазбасындағы белгілер|cues in the soundtrack
запоздалые выходы|кеш шыққан көріністер|late entrances
Перед второй серией показов провели дополнительные репетиции.|Екінші көрсетілімдер алдында қосымша дайындық өтті.|The cast had extra rehearsals before the second run.
число репетиций|дайындық саны|number of rehearsals

Пункт переработки|Қайта өңдеу орны|Recycling station
В контейнер для бумаги часто бросали упаковку с пластиком.|Қағаз жәшігіне пластигі бар қаптаманы жиі тастайтын.|People put plastic-lined packaging in the paper bin.
перечень материалов|материалдар тізімі|a list of materials
фотографии подходящих отходов|жарамды қалдық суреттері|pictures of accepted items
примеси пластика|пластик қоспалары|plastic contaminants
Столовая одновременно заменила упаковку на бумажную.|Асхана сол кезде қағаз қаптамаға көшті.|The canteen switched to paper packaging at the same time.
материал упаковки|қаптама материалы|packaging material

Автобусный узел|Автобус торабы|Bus interchange
Пассажиры опаздывали на пересадку между двумя платформами.|Жолаушылар екі платформа арасында автобус ауыстыруға кешігетін.|Passengers missed connections between two platforms.
расписание на стене|қабырғадағы кесте|a wall timetable
указатели времени в пути|жол уақытын көрсететін белгілер|walking time signs
пропущенные пересадки|үлгермеген ауысулар|missed connections
Перевозчик увеличил время ожидания второго автобуса.|Тасымалдаушы екінші автобустың күту уақытын ұзартты.|The operator made the second bus wait longer.
время ожидания автобуса|автобустың күту уақыты|bus waiting time

Кружок керамики|Керамика үйірмесі|Pottery club
Изделия трескались при сушке у окна.|Терезе алдында кепкен бұйымдар жарылып кететін.|Pieces cracked while drying by the window.
открытый стеллаж|ашық сөре|an open rack
защитный экран от солнца|күннен қорғайтын қалқан|a sun shield
трещины при сушке|кептіру кезіндегі жарықтар|drying cracks
Во второй период почти каждый день шёл дождь.|Екінші кезеңде күн сайын дерлік жаңбыр жауды.|It rained almost every day during the second period.
влажность воздуха|ауа ылғалдылығы|air humidity

Архив воспоминаний|Естеліктер мұрағаты|Memory archive
В аудиозаписях интервью часто отсутствовало название села.|Сұхбат жазбаларында ауыл атауы жиі айтылмай қалатын.|Interviews often lacked the village name.
памятка в блокноте|дәптердегі еске салу|a notebook reminder
обязательное поле в форме|нысандағы міндетті жол|a mandatory form field
пропуски названия села|ауыл атауының болмауы|missing village names
Новые интервью записывали только опытные сотрудники.|Жаңа сұхбаттарды тек тәжірибелі қызметкерлер жазды.|Only experienced staff recorded the new interviews.
стаж сотрудников|қызметкерлер өтілі|staff experience

Прокат велосипедов|Велосипед жалдау|Bicycle hire
Прокатные велосипеды оставляли за пределами стоянки.|Жалға алынған велосипедтерді тұрақтан тыс қалдыратын.|Rental bicycles were left outside the parking area.
схема в приложении|қосымшадағы сызба|an in-app diagram
яркая разметка на асфальте|асфальттағы ашық түсті сызықтар|bright pavement markings
нарушения границ стоянки|тұрақ шегінен шығу|parking boundary violations
Площадку расширили за счёт пустующей полосы.|Бос жолақ есебінен тұрақ кеңейді.|An unused strip was added to the parking area.
размер стоянки|тұрақ көлемі|parking area size

Карта звёзд|Жұлдыз картасы|Star chart
На вечерних занятиях участники неверно ориентировали карту неба.|Кешкі сабақта қатысушылар аспан картасын қате бағыттап жүрді.|Participants held their star charts the wrong way round at night.
памятка на обороте|артқы беттегі түсіндірме|instructions on the back
светящаяся отметка севера|солтүстікті көрсететін жарық белгі|a luminous north marker
ошибки ориентации карты|картаны бағыттау қателері|chart orientation errors
Вторую серию наблюдений перенесли за город, где было темнее.|Екінші бақылау қала сыртындағы қараңғы жерге ауыстырылды.|The second series took place at a darker site outside town.
освещённость площадки|алаңның жарық деңгейі|ambient light

Ярмарка семян|Тұқым жәрмеңкесі|Seed fair
При обмене семенами терялись сведения о годе сбора.|Тұқым алмасқанда жиналған жыл туралы мәлімет жоғалатын.|During seed swaps the harvest year was often lost.
общая тетрадь|ортақ дәптер|a shared notebook
штамп на каждом конверте|әр қалтадағы мөр|a stamp on each envelope
конверты без года сбора|жылы жазылмаған қалталар|envelopes without harvest years
На ярмарку пришло меньше новых участников.|Жәрмеңкеге жаңадан келгендер азайды.|Fewer first-time participants attended the fair.
доля новичков|жаңа қатысушылар үлесі|share of newcomers\n\nШкольный музей|Мектеп музейі|School museum
В каталоге экспонатов часто забывали указывать дарителя.|Жәдігерлер тізімінде сыйға тартқан адамды жиі көрсетпейтін.|The catalogue often omitted the donor of an exhibit.
бумажная анкета|қағаз сауалнама|a paper questionnaire
карточка с примером заполнения|толтыру үлгісі бар карточка|a sample record card
записи без имени дарителя|сыйлаушының аты жоқ жазбалар|records without donor names
Часть новых экспонатов поступила вместе с готовыми описаниями.|Жаңа жәдігерлердің бір бөлігі дайын сипаттамамен келді.|Some new exhibits arrived with completed descriptions.
наличие готовых описаний|дайын сипаттаманың болуы|availability of descriptions

Бюро находок|Табылған заттар бөлімі|Lost property desk
Посетители долго ждали, пока отыщется их вещь.|Адамдар өз заты табылғанша ұзақ күтетін.|Visitors waited a long time for staff to locate their belongings.
хранение по дате|күн бойынша сақтау|storage by date
распределение по типу вещи|зат түріне қарай бөлу|grouping by item type
поиски дольше десяти минут|он минуттан асқан іздеу|searches over ten minutes
Второй сотрудник стал помогать в часы пик.|Қарбалас уақытта екінші қызметкер көмектесе бастады.|Another employee began helping at peak times.
число сотрудников|қызметкерлер саны|staff numbers

Экомаршрут|Экобағыт|Nature walk
Участники прогулок оставляли мусор у родника.|Серуенге шыққандар бұлақ маңында қоқыс қалдыратын.|Walkers left litter near the spring.
плакат на старте|бастапқы жердегі плакат|a poster at the start
выдача многоразовых мешков|көп рет қолданылатын қаптарды тарату|distribution of reusable bags
находки мусора у воды|су маңынан табылған қоқыс|pieces of litter near water
На маршруте стала работать уборочная бригада.|Бағытта тазалық тобы жұмыс істей бастады.|A cleaning crew began working along the route.
график уборки|тазалау кестесі|cleaning schedule

Шахматный турнир|Шахмат турнирі|Chess tournament
Игроки путали номера столов перед началом тура.|Ойыншылар тур басталарда үстел нөмірлерін шатастыратын.|Players mixed up table numbers before each round.
список в коридоре|дәліздегі тізім|a list in the corridor
персональные талоны с номером|нөмірі бар жеке талондар|individual numbered slips
ошибки рассадки|орынға қате отыру|seating errors
В полуфинале в зале осталось вдвое меньше столов.|Жартылай финалда залдағы үстел саны екі есе азайды.|The number of tables halved in the semi-final.
количество столов|үстел саны|number of tables

Кружок перевода|Аударма үйірмесі|Translation club
Один термин переводили по-разному в соседних главах.|Көршілес тарауларда бір термин әртүрлі аударылатын.|The same term was translated differently in adjacent chapters.
личные заметки|жеке жазбалар|personal notes
общий словарь группы|топтың ортақ сөздігі|a shared glossary
расхождения в терминах|терминдердегі алшақтық|terminology inconsistencies
Новые главы редактировал один человек вместо трёх.|Жаңа тарауларды үш адамның орнына бір адам өңдеді.|One person edited the new chapters instead of three.
число редакторов|редакторлар саны|number of editors

Курьерская служба|Жеткізу қызметі|Delivery service
Курьеры ошибались при выборе подъезда.|Жеткізушілер кіреберісті жиі шатастыратын.|Couriers went to the wrong entrances.
адрес в сообщении|хабарламадағы мекенжай|an address in a message
фотография нужного входа|қажетті кіреберіс суреті|a photo of the correct entrance
ошибки выбора подъезда|кіреберісті таңдау қателері|entrance errors
В этот период заказы принимали только из одного микрорайона.|Осы кезеңде тапсырыстар тек бір шағын ауданнан қабылданды.|Orders during this period came from just one neighbourhood.
география заказов|тапсырыстар аумағы|delivery area`.split('\n\n').map(row=>row.split('\n').map(t));
const words=s=>s.trim().split(/\s+/).length;
group('reading',1,'Чтение документов|Құжаттарды оқу|Reading documents');
for(const [n,p] of projects.entries()){
 if(n===16)group('reading',5,'Новые исследования|Жаңа зерттеулер|New investigations');
 if(n && n<16 && n%4===0)group('reading',n/4+1,['','Наблюдения и выводы|Бақылау мен қорытынды|Observation and inference','Анализ аргументов|Дәлелдерді талдау|Evaluating arguments','Сравнение источников|Деректерді салыстыру|Comparing sources'][n/4]);
 const [title,problem,old,change,metric,conflict,factor]=p;
 const other=projects[(n+3)%(n<16?16:22)];
 const x=22+n,y=6+n%5,z=y+2+n%4;
 const text=(ru,kk,en)=>tr((i,l)=>[ru,kk,en][i].replace(/@(\d+)/g,(_,k)=>p[k][l]).replace(/#(\d+)/g,(_,k)=>other[k][l]));
 const pick=(...args)=>args.map(x=>typeof x==='string'?t(x):x);
 const nearby=i=>[p[i],...[1,4,9].map(j=>projects[(n+j)%(n<16?16:22)][i])];
 const records=[];
 function article(kind,body,lo,hi){
   const context={title:tr((i,l)=>title[l]+' · '+t(kind)[l]),body};
   for(const l of lang){
     const length=words(body[l]);
     if(length<lo||length>hi)throw Error(n+' '+l+' '+length+' '+lo+' '+hi);
   }
   return (s,choices,exp)=>{
     records.push({prompt:tr((i,l)=>'«'+title[l]+'». '+t(s)[l]),choices,context,explanation:typeof exp==='string'?t(exp):exp});
   };
 }
 const short=text(
 `@1 Поэтому команда «@0» приглашает помощников. В субботу в ${9+n%4}:00 координатор покажет, как работает новый способ. В прошлом сезоне применялся другой подход (@2). Теперь проверяется новая идея — @3. Желающие могут присутствовать без регистрации, однако заполнять лист наблюдений смогут лишь те, кто прошёл вводный инструктаж. Фотографировать лица участников запрещено. После встречи можно оставить анонимный отзыв в коробке у выхода.`,
 `@1 Сол себепті «@0» тобы көмекшілерді шақырады. Сенбі күні сағат ${9+n%4}:00-де үйлестіруші жаңа тәсілдің қалай жұмыс істейтінін көрсетеді. Бұған дейін басқа амал қолданылды (@2). Енді жаңа ұсыныс сыналады. Ол — @3. Кездесуге алдын ала тіркелмей келуге болады. Алайда бақылау парағын тек кіріспе сабақтан өткен адам толтыра алады. Қатысушылардың жүзін суретке түсіруге тыйым салынады. Кездесу соңында шығаберістегі жәшікке аты-жөніңізді жазбай пікір қалдыра аласыз.`,
 `@1 That is why the team behind “@0” is inviting volunteers. On Saturday at ${9+n%4}:00 the coordinator will demonstrate the new approach. Last season the team used @2. The new proposal is @3. Anyone can attend without registering, but only people who complete the introductory briefing may fill in an observation sheet. Do not photograph participants’ faces. At the end you can leave anonymous feedback in the box by the exit.`);
 const a=article('Объявление|Хабарландыру|Notice',short,60,100);
 a(['Что будут проверять в субботу?|Сенбіде нені сынайды?|What will be tested on Saturday?',
 'Какой способ упомянут как прежний?|Бұрынғы тәсіл қайсы?|Which approach was used before?',
 'Из-за какой трудности пригласили помощников?|Қандай қиындыққа байланысты көмекшілер шақырылды?|Which difficulty prompted the call for volunteers?',
 'Что команда хочет изменить по сравнению с прошлым сезоном?|Топ өткен маусыммен салыстырғанда нені жаңартқысы келеді?|What does the team plan to try instead of last season’s approach?'][n%4],
 n%4===2?nearby(1):n%4===1?[old,change,other[2],other[3]]:[change,old,other[2],other[3]],text('Проблема описана в начале. @1 Прежний способ — @2. На смену ему предложен новый — @3.','Мәселе басында айтылған. @1 Бұрынғы амал — @2. Жаңа ұсыныс — @3.','The notice starts with the issue. @1 The previous approach was @2. Its proposed replacement is @3.'));
 const rules=[
 ['Кому разрешено заполнять лист?|Парақты кім толтыра алады?|Who may fill in a sheet?', 'Прошедшим инструктаж|Кіріспе сабақтан өткендер|People who completed the briefing','Всем зрителям|Барлық көрермен|All spectators','Только фотографам|Тек фотографтар|Only photographers','Только авторам отзывов|Тек пікір жазғандар|Only feedback writers'],
 ['Что можно сделать без регистрации?|Тіркелмей не істеуге болады?|What can you do without registering?', 'Прийти на встречу|Кездесуге келу|Attend the meeting','Снять лица крупным планом|Адамның жүзін жақыннан түсіру|Photograph faces','Заполнить лист без инструктажа|Кіріспе сабақсыз парақ толтыру|Record data without a briefing','Получить удостоверение|Куәлік алу|Receive a certificate'],
 ['Как оставить отзыв без имени?|Аты-жөнсіз пікірді қалай қалдырады?|How can you leave anonymous feedback?', 'Использовать ящик у выхода|Шығаберістегі жәшікке салу|Use the exit box','Позвонить ведущему|Жүргізушіге хабарласу|Phone the host','Записаться в журнал|Журналға жазылу|Sign the log','Отправить снимок лица|Бет суретін жіберу|Send a portrait'],
 ['Какое действие прямо запрещено?|Қай әрекетке тікелей тыйым салынған?|What is explicitly forbidden?', 'Снимать лица|Адамдардың жүзін түсіру|Photographing faces','Оставлять отзыв|Пікір қалдыру|Giving feedback','Прийти без записи|Тіркелмей келу|Attending without registration','Пройти инструктаж|Кіріспе сабақтан өту|Taking the briefing']
 ][n%4];
 a(rules[0],pick(...rules.slice(1)),tr((i,l)=>short[l].split('. ').slice(-3).join('. ')));
 const middle=text(
 `Группа «@0» решила проверить впечатления с помощью журнала. @1 В журнале была отдельная строка «@4». Сначала действовал прежний способ (@2). В ста наблюдениях отметку в этой строке поставили ${x} раз. Затем появился новый вариант (@3). На следующую сотню наблюдений пришлось ${y} отметок. Один из участников предложил убрать записи первого дня, потому что тогда все ещё привыкали к правилам. Редактор возразил, что такое исключение следовало обсудить заранее. В итоге таблицу оставили без изменений. В подписи редактор попросил привести оба результата и указать размер каждой выборки. От громкого заголовка о доказанной пользе отказались. @5 Отделить влияние этого обстоятельства по имеющимся записям оказалось невозможно. Для проверки решили повторить наблюдения.`,
 `«@0» тобы өз әсерін журналдағы деректермен тексеруді ұйғарды. @1 Журналда «@4» деген жеке жол болды. Әуелі бұрынғы әдіс қолданылды (@2). Алғашқы жүз бақылаудың ішінде осы жолға ${x} рет белгі қойылды. Кейін жаңа нұсқа енгізілді (@3). Келесі жүз бақылауда ${y} белгі тіркелді. Топ мүшелерінің бірі алғашқы күннің жазбаларын алып тастауды ұсынды, себебі ол кезде жұрт ережеге енді үйреніп жатқан еді. Редактор мұндай шешімді алдын ала талқылау керек екенін айтты. Ақырында кесте өзгеріссіз қалды. Кесте астына екі нәтижені де жазып, әр кезеңде қанша бақылау жүргізілгенін көрсетуді сұрады. Пайдасы толық дәлелденді деген тақырыптан бас тартты. @5 Қолдағы жазбалардан бұл жағдайдың жеке әсерін ажырату мүмкін болмады. Сондықтан топ бақылауды тағы бір рет қайталауға келісті.`,
 `The “@0” team checked its impressions against a log. @1 The log had a separate line for “@4”. The first method was @2. In a hundred observations that line was marked ${x} times. The team then introduced @3. In the next hundred observations there were ${y} marks. A volunteer wanted to drop the first day because people were still learning the rules. The editor argued that exclusions should have been agreed in advance. They kept the table unchanged. The caption had to include both results and the size of each sample. They rejected a headline claiming proven benefits. @5 The records could not separate the effect of this circumstance. The team decided to repeat the observations.`);
 const b=article('Записи группы|Топ жазбалары|Team log',middle,100,150);
 b('Что именно отмечали в журнале?|Журналда нақты нені белгіледі?|What did the team record?',nearby(4),text('Для этого выделили строку «@4».','Оған «@4» деген жол бөлінді.','The dedicated line was for “@4”.'));
 b('Сколько отметок было после изменения?|Өзгерістен кейін неше белгі болды?|How many marks followed the change?',[y,x,100,x+y].map(v=>tr(()=>String(v))),text(`Вторая сотня дала ${y} отметок, первая — ${x}.`,`Екінші жүздікте ${y}, алғашқы жүздікте ${x} белгі болды.`,`The second hundred yielded ${y} marks compared with ${x} in the first.`));
 const editor=n%2===0;
 b(editor?'Почему первый день оставили?|Бірінші күнді неге қалдырды?|Why was the first day retained?':'Что помешало доказать причину изменения?|Өзгерістің себебін дәлелдеуге не кедергі болды?|What prevented a causal conclusion?',
 editor?pick('Исключение не согласовали заранее|Алып тастау алдын ала келісілмеді|No exclusion was agreed in advance','Журнал потеряли|Журнал жоғалды|The log was lost','Все результаты равны|Нәтиже бірдей|All results matched','Других дней не было|Басқа күн болмады|It was the only day'):nearby(6),
 editor?'Редактор отверг изменение правил после сбора данных.|Редактор дерек жиналған соң ережені өзгертуді қолдамады.|The editor opposed changing the rules after collection.':conflict);

 const long=text(
 `В редакции школьного журнала поспорили о том, что значит удачный опыт. Поводом стали два письма из разных кружков. В первом, с пометкой «@0», описана такая ситуация. @1 Прежнее решение (@2) заменили новым (@3). В отчёте показатель «@4» стал ниже. Авторы сразу предложили применить новинку во всех группах. В конце письма была приписка, которую легко пропустить. @5

Второе письмо пришло из проекта «#0». #1 Его участники выбрали другой порядок проверки. За одну неделю они сравнили два подхода. В первой группе использовали прежний вариант (#2), во второй опробовали новый (#3). На следующей неделе группы обменялись способами. Так хотели выяснить, не объясняется ли преимущество одной группы её прежним опытом. В обоих случаях показатель «#4» оказался ниже с новым способом. Однако наблюдения длились всего две недели.

Редакция напечатала оба письма рядом. Под ними оставили вопрос для читателя. Какой результат вы согласились бы назвать обнадёживающим, а какой сочли бы окончательным? Сама редакция предложила первой команде повторить сравнение при сходных условиях, а второй — вернуться к наблюдениям через месяц. Авторы писем согласились прислать продолжение, даже если новые результаты будут расходиться с первыми.`,
 `Мектеп журналының редакциясында сәтті тәжірибе деген не екені туралы пікірталас басталды. Оған екі үйірмеден келген хат себеп болды. «@0» деп белгіленген бірінші хатта мынадай жағдай сипатталды. @1 Бұрынғы шешімнің (@2) орнына жаңа тәсіл енгізілді (@3). Есепте «@4» көрсеткіші төмендеді. Авторлар жаңалықты барлық топқа бірден ұсынды. Бірақ хат соңында көзге бірден түспейтін шағын ескерту бар еді. @5

Екінші хат «#0» жобасынан келді. #1 Бұл топ тексерудің басқа тәртібін таңдады. Бір апта бойы екі тәсілді қатар салыстырды. Бірінші топ бұрынғы нұсқаны қолданды (#2), ал екінші топ жаңа нұсқаны сынады (#3). Келесі аптада топтар өзара әдістерін алмастырды. Осылайша бір топтың артықшылығы оның бұрынғы тәжірибесіне байланысты ма деген сұрақты тексергісі келді. Екі жағдайда да жаңа тәсіл қолданылғанда «#4» көрсеткіші төмен болды. Дегенмен бақылау небәрі екі аптаға созылды.

Редакция екі хатты қатар жариялады. Соңында оқырманға сұрақ қойды. Қай нәтижені үміт күттіретін, ал қайсысын түпкілікті деп атар едіңіз? Редакция бірінші топқа ұқсас жағдайда қайта салыстыруды, ал екінші топқа бір айдан кейін бақылауды жалғастыруды ұсынды. Екі хаттың авторлары да жаңа нәтиже бұрынғы дерекке қайшы келсе де, жалғасын жіберуге келісті.`,
 `The school magazine debated what counts as a successful trial. Two letters from different clubs sparked the discussion. The first, labelled “@0”, described a problem. @1 The club replaced @2 with @3. The reported figure for “@4” went down. The writers immediately recommended the change for every group. But a short note at the end of the letter was easy to overlook. @5

The second letter came from “#0”. #1 This team tested things differently. For one week they compared two approaches side by side. One group used #2 while the other tried #3. The following week they exchanged methods. They wanted to see whether one group simply had more experience. In both comparisons the figure for “#4” was lower with the new method. Yet the trial lasted just two weeks.

The editors printed the letters together and asked readers which result looked promising and which they would consider conclusive. They advised the first team to repeat the comparison under similar conditions and the second to take another look a month later. The writers promised a follow-up even if the findings contradicted their earlier reports.`);
 const c=article('Письма в редакцию|Редакцияға хаттар|Letters to the editor',long,150,350);
 c('Какой вывод первой команды редакция считает преждевременным?|Редакция бірінші топтың қай тұжырымын асығыс деп санайды?|Which proposal from the first team did the editors consider premature?',
 pick(change,old,other[3],other[2]),text('Авторы предложили повсеместно внедрить новый способ — @3. @5','Авторлар жаңа тәсілді барлық топқа ұсынды (@3). @5','The writers wanted everyone to adopt @3. @5'));
 c('О какой проблеме написали во втором письме?|Екінші хатта қандай мәселе көтерілді?|Which problem was raised in the second letter?',
 [other[1],problem,projects[(n+1)%(n<16?16:22)][1],projects[(n+6)%(n<16?16:22)][1]],other[1]);
 c('Что использовала первая группа второго проекта на второй неделе?|Екінші жобаның бірінші тобы екінші аптада нені қолданды?|What did group one of the second project use in week two?',
 [other[3],other[2],change,old],text('После обмена первая группа получила новый способ — #3.','Алмасудан кейін бірінші топ жаңа тәсілге көшті (#3).','After the exchange group one used #3.'));
 const inference=[
 ['Зачем группы поменялись способами?|Топтар неліктен әдістерін алмастырды?|Why did the groups swap methods?',
 'Проверить влияние опыта|Тәжірибе әсерін тексеру|To check the effect of experience','Сократить число участников|Қатысушыларды азайту|To reduce group sizes','Заменить редактора|Редакторды ауыстыру|To replace the editor','Скрыть ошибку|Қатені жасыру|To hide an error',
 'Сравнивали методы в обеих группах, чтобы отделить эффект метода от опыта группы.|Әдіс ықпалын топ тәжірибесінен ажырату үшін екі топта да салыстырды.|Both groups tried both methods to distinguish experience from the method itself.'],
 ['Что ограничивает вывод из второго письма?|Екінші хаттың қорытындысын не шектейді?|What limits the conclusion of the second letter?',
 'Короткий период проверки|Сынақтың қысқа мерзімі|Short observation period','Отсутствие сравнения|Салыстыру жоқ|No comparison','Пропажа данных|Деректер жоғалды|Missing records','Отказ публиковать|Жариялаудан бас тарту|Refusal to publish',
 'Две недели не показывают, сохранится ли результат через месяц.|Екі аптадан бір айдан кейінгі нәтиже анықталмайды.|Two weeks do not establish whether the effect will last a month.'],
 ['Какую функцию выполняет приписка?|Қосымша ескертудің қызметі қандай?|What is the purpose of the short note?',
 'Даёт другое возможное объяснение|Басқа ықтимал себеп береді|It suggests another explanation','Называет дату издания|Басылым күнін атайды|It dates the issue','Подтверждает точную причину|Нақты себепті растайды|It proves causation','Представляет второй проект|Екінші жобамен таныстырады|It introduces the other project',
 'Одновременно с методом изменились и условия.|Әдіспен бірге жағдай да өзгерген.|Conditions changed alongside the method.'],
 ['Какой признак отличает вторую проверку от первой?|Екінші тексерудің біріншіден айырмасы неде?|What distinguishes the second trial?',
 'Обмен методами между группами|Топтардың әдіс алмасуы|Groups exchanged methods','Письмо в журнал|Журналға хат|A magazine letter','Улучшение показателя|Көрсеткіштің жақсаруы|An improved figure','Обещание продолжения|Жалғасын уәде ету|A promised follow-up',
 'Только второе письмо описывает смену методов между группами.|Тек екінші хатта топтардың әдіс алмасуы сипатталған.|Only the second letter describes groups exchanging methods.']
 ][n%4];
 c(inference[0],pick(...inference.slice(1,5)),inference[5]);
 c('Какое обстоятельство первой проверки важно учесть при повторении?|Бірінші сынақты қайталағанда қандай жағдайды ескеру қажет?|Which condition in the first trial should be considered in a repeat?',nearby(6),conflict);
 const label=kind=>tr((i,l)=>title[l]+' · '+t(kind)[l]);
 unit(label('Факты|Деректер|Facts'),records.slice(0,5),{levels:'AAAAB',passages:[2,3],skills:['story-'+n]});
 unit(label('Выводы|Қорытындылар|Inferences'),records.slice(5),{levels:'ABBCC',passages:[5],skills:['story-'+n,'story-'+((n+3)%(n<16?16:22))]});
}

group('math',5,'Смешанные задачи|Аралас есептер|Mixed problems');
for(let i=0;i<12;i++){
  const batch=batches[i].slice(40);
  for(const [j,ix] of [[0,1,2,5,9],[3,4,6,7,8]].entries()){
    const num=2*i+j+1;
    unit(t('Расчёты на практике · '+num+'|Тәжірибелік есептер · '+num+'|Applied problems · '+num),
      ix.map(k=>batch[k]),{levels:j?'AABBC':'AAABC',domains:j?'41343':'12324',skills:ix.map(k=>'math-'+(40+k))});
  }
}
const cases=JSON.parse(fs.readFileSync(new URL('../history_cases.json',dir)));
extend({t,tr,seq,shuffled,group,unit,cases});
assert.deepEqual(totals,{history:486,math:720,reading:220});
expandBank({t,tr,seq,shuffled,group,unit,problems,facts,projects,cases});
assert.deepEqual(totals,{history:1712,math:880,reading:920});
for(const [subject,n] of Object.entries({history:2000,math:1000,reading:1000})){
 const lessons=index.sections.filter(s=>s.subject===subject).flatMap(s=>s.lessons);
 const ids=lessons.flatMap(l=>l.ids);
 if(subject==='history')ids.push(...cases.flatMap(c=>c.questions.map(q=>q.id)));
 assert.equal(ids.length,n);
 assert.equal(new Set(ids).size,ids.length);
}
for(const [id,rows] of files)fs.writeFileSync(path(id),JSON.stringify(rows,null,2)+'\n');
fs.writeFileSync(path('index'),JSON.stringify(index,null,2)+'\n');
console.log(totals);

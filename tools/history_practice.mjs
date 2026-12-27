// Original exercises. Chronological cross-checks: Kazakhstan Tarihy,
// https://e-history.kz/ru/news/show/{50001625,50001627,50001634,50001636,50001645}
const chronology = `Тюркские государства|Түркі мемлекеттері|Turkic states
552;Возникновение Тюркского каганата|Түрік қағанатының құрылуы|Formation of the Turkic Khaganate
603;Разделение Тюркского каганата на западную и восточную части|Түрік қағанатының батыс және шығыс бөліктерге бөлінуі|Division into the Western and Eastern Turkic khaganates
704;Начало Тюргешского каганата|Түргеш қағанатының құрылуы|Rise of the Turgesh Khaganate
751;Битва у Атлаха на Таласе|Талас бойындағы Атлах шайқасы|Battle of Atlakh on the Talas
756;Начало власти карлуков в Жетысу|Жетісуда қарлұқтар билігінің басталуы|Beginning of Karluk rule in Zhetysu

От Отрара до Золотой Орды|Отырардан Алтын Ордаға дейін|From Otrar to the Golden Horde
870;Традиционная дата рождения аль-Фараби|Әл-Фарабидің дәстүрлі туған жылы|Traditional birth date of al-Farabi
942;Начало государства Караханидов по школьной периодизации|Мектептік кезеңдеу бойынша Қарахан мемлекетінің құрылуы|Start of the Karakhanid state in the school timeline
960;Принятие ислама как государственной религии Караханидами|Қарахан мемлекетінде исламның мемлекеттік дінге айналуы|Adoption of Islam as the Karakhanid state religion
1312;Начало правления Узбек-хана в Золотой Орде|Алтын Ордада Өзбек хан билігінің басталуы|Start of Uzbek Khan’s reign in the Golden Horde
1382;Поход Тохтамыша с захватом Москвы|Тоқтамыстың Мәскеуді басып алған жорығы|Tokhtamysh’s capture of Moscow

Ханы и защита степи|Хандар және дала қорғанысы|Khans and defence of the steppe
1428;Начало правления Абулхаира в Восточном Дешт-и-Кыпчаке|Шығыс Дешті Қыпшақта Әбілқайыр билігінің басталуы|Start of Abulkhair’s rule in eastern Dasht-i Qipchaq
1538;Начало ханствования Хакназара|Хақназар хан билігінің басталуы|Beginning of Haqnazar Khan’s rule
1643;Сражение Жангира с джунгарами у Орбулака|Жәңгірдің Орбұлақта жоңғарлармен шайқасы|Zhangir’s battle against the Dzungars at Orbulak
1680;Вступление Тауке на ханский престол|Тәукенің хан тағына отыруы|Accession of Tauke Khan
1723;Начало бедствия «Ақтабан шұбырынды»|«Ақтабан шұбырынды» апатының басталуы|Onset of the Great Disaster

Сопротивление и реформы|Қарсылық пен реформалар|Resistance and reforms
1726;Собрание представителей жузов в Ордабасы|Ордабасыда жүз өкілдерінің бас қосуы|Assembly of representatives of the zhuzes at Ordabasy
1771;Избрание Абылая ханом в Туркестане|Түркістанда Абылайдың хан сайлануы|Election of Abylai as khan in Turkestan
1783;Начало движения Сырыма Датулы|Сырым Датұлы қозғалысының басталуы|Outbreak of Syrym Datuly’s uprising
1822;Устав о сибирских киргизах и реформа в Среднем жузе|Сібір қырғыздары туралы жарғы және Орта жүздегі реформа|Siberian Kirghiz charter and reform in the Middle Zhuz
1824;Оренбургский устав и реформа в Младшем жузе|Орынбор жарғысы және Кіші жүздегі реформа|Orenburg charter and reform in the Junior Zhuz

Личности XIX века|XIX ғасыр тұлғалары|People of the nineteenth century
1835;Рождение исследователя Шокана Уалиханова|Зерттеуші Шоқан Уәлихановтың дүниеге келуі|Birth of the scholar Shokan Ualikhanov
1837;Начало восстания под руководством Кенесары|Кенесары бастаған көтерілістің басталуы|Start of the revolt led by Kenesary
1841;Рождение педагога Ибрая Алтынсарина|Ағартушы Ыбырай Алтынсариннің дүниеге келуі|Birth of the educator Ybyrai Altynsarin
1858;Рождение поэта Шакарима Кудайбердыулы|Ақын Шәкәрім Құдайбердіұлының дүниеге келуі|Birth of the poet Shakarim Kudaiberdiuly
1866;Рождение будущего лидера Алаш Алихана Букейхана|Болашақ Алаш жетекшісі Әлихан Бөкейханның дүниеге келуі|Birth of future Alash leader Alikhan Bokeikhan

Печать и политические движения|Баспасөз және саяси қозғалыстар|Press and political movements
1893;Расшифровка древнетюркского письма Вильгельмом Томсеном|Вильгельм Томсеннің көне түркі жазуын оқуы|Vilhelm Thomsen’s decipherment of the Old Turkic script
1913;Выход первого номера газеты «Қазақ»|«Қазақ» газетінің алғашқы санының шығуы|First issue of the newspaper Qazaq
1916;Восстание после июньского указа о тыловых работах|Маусымдағы тыл жұмысы туралы жарлықтан кейінгі көтеріліс|Revolt after the June decree on rear labour
1917;Решение Второго Всеказахского съезда об Алаш-Орде|Екінші жалпықазақ съезінің Алашорда туралы шешімі|Decision on Alash Orda by the Second All-Kazakh Congress
1919;Учреждение Казревкома|Қазревкомның құрылуы|Establishment of Kazrevkom

Столицы и учреждения 1920-х|1920 жылдардағы астаналар мен мекемелер|Capitals and institutions in the 1920s
1920;Декрет об образовании автономии со столицей в Оренбурге|Астанасы Орынбор болған автономияны құру туралы декрет|Decree establishing the autonomous republic centred in Orenburg
1925;Перенос республиканской столицы из Оренбурга в Кызылорду|Республика астанасының Орынбордан Қызылордаға көшуі|Transfer of the capital from Orenburg to Kyzylorda
1926;Открытие казахского национального театра в Кызылорде|Қызылордада қазақ ұлттық театрының ашылуы|Opening of the Kazakh national theatre in Kyzylorda
1928;Открытие первого высшего учебного заведения в Алма-Ате|Алматыда алғашқы жоғары оқу орнының ашылуы|Opening of the first higher education institution in Alma-Ata
1929;Перенос столицы из Кызылорды в Алма-Ату|Астананың Қызылордадан Алматыға көшуі|Transfer of the capital from Kyzylorda to Alma-Ata

Казахская ССР и послевоенные перемены|Қазақ КСР және соғыстан кейінгі өзгерістер|Kazakh SSR and post-war changes
1936;Получение Казахстаном статуса союзной республики|Қазақстанның одақтас республика мәртебесін алуы|Kazakhstan gaining Union republic status
1937;Первая Конституция Казахстана в статусе союзной республики|Қазақстанның одақтас республика ретіндегі тұңғыш Конституциясы|First constitution of Kazakhstan as a Union republic
1946;Создание республиканской Академии наук|Республикалық Ғылым академиясының құрылуы|Founding of the republic’s Academy of Sciences
1949;Первое испытание атомной бомбы на Семипалатинском полигоне|Семей полигонындағы алғашқы атом бомбасының сынағы|First atomic bomb test at Semipalatinsk
1954;Начало массового освоения целины|Тың игерудің жаппай басталуы|Start of the mass Virgin Lands campaign

Общественные перемены|Қоғамдық өзгерістер|Social change
1959;Выступления рабочих в Темиртау|Теміртаудағы жұмысшылар толқуы|Workers’ unrest in Temirtau
1978;Принятие последней Конституции Казахской ССР|Қазақ КСР-інің соңғы Конституциясының қабылдануы|Adoption of the final constitution of the Kazakh SSR
1979;Выступления в Целинограде против проекта немецкой автономии|Целиноградтағы неміс автономиясы жобасына қарсылық|Protests in Tselinograd against proposed German autonomy
1986;Декабрьские выступления молодёжи в Алма-Ате|Алматыдағы жастардың Желтоқсан көтерілісі|December youth protests in Alma-Ata
1989;Признание казахского языка государственным по закону о языках Казахской ССР|Қазақ КСР-інің тіл туралы заңы бойынша қазақ тіліне мемлекеттік мәртебе берілуі|Recognition of Kazakh as the state language under the Kazakh SSR language law

Казахстан на мировой арене|Қазақстан әлемдік аренада|Kazakhstan on the world stage
1992;Первый Всемирный курултай казахов в Алматы|Алматыда қазақтардың тұңғыш дүниежүзілік құрылтайының өтуі|First World Congress of Kazakhs in Almaty
1997;Акмола становится столицей вместо Алматы|Алматының орнына Ақмоланың астана болуы|Akmola replacing Almaty as capital
2010;Председательство Казахстана в ОБСЕ|Қазақстанның ЕҚЫҰ-ға төрағалығы|Kazakhstan chairing the OSCE
2011;Проведение седьмых зимних Азиатских игр|Жетінші қысқы Азия ойындарының өтуі|Hosting the seventh Asian Winter Games
2017;Международная выставка ЭКСПО в Астане|Астанадағы халықаралық ЭКСПО көрмесі|International EXPO in Astana`;

export function timeline(t) {
  const themes=chronology.split('\n\n').map(block=>{
    const [heading,...lines]=block.split('\n');
    const events=lines.map(line=>{
      const [year,name]=line.split(';');
      return {year:Number(year),name:t(name)};
    });
    if(events.length!==5||events.some((e,i)=>!e.year||i>0&&e.year<=events[i-1].year))throw Error(heading);
    return {heading:t(heading),events};
  });
  return themes;
}
export function extend({t,tr,seq,shuffled,group,unit,cases}) {
  const themes=timeline(t);
  const date=e=>tr(()=>String(e.year));
  const explain=rows=>tr((_,l)=>rows.map(e=>e.year+' — '+e.name[l]).join('. ')+'.');
  const titles=['События по датам|Жылдар мен оқиғалар|Events by date','Лента времени|Уақыт сызығы|Timelines','Сравнение эпох|Дәуірлерді салыстыру|Comparing periods'];
  const pool=themes.flatMap(g=>g.events);
  for(const [mode,label] of titles.entries()){
    group('history',5+mode,label);
    for(const [g,{heading,events}] of themes.entries()){
      unit(heading,events.map((e,i)=>{
        const seed=3301*(1+5*g+i);
        const others=shuffled(events.filter(item=>item!==e),seed);
        if(mode===0){
          const askYear=(i+g)%2===0;
          const prompt=askYear? tr((_,l)=>t('В каком году это произошло?|Бұл оқиға қай жылы болды?|In which year did this happen?')[l]+' '+e.name[l]):
            t('Что произошло в '+e.year+' году?|'+e.year+' жылы қандай оқиға болды?|What happened in '+e.year+'?');
          return {prompt,choices:[e,...others.slice(0,3)].map(x=>askYear?date(x):x.name),explanation:explain([e])};
        }
        if(mode===1){
          // Five distinct triples for each historical period.
          const ordered=[e,events[(i+1)%5],events[(i+3)%5]].sort((a,b)=>a.year-b.year);
          const display=shuffled(ordered,seed+39);
          const descending=(i+g)%2===0;
          const question=t(descending?'Расположите от позднего события к раннему.|Кейінгі оқиғадан ертерегіне қарай реттеңіз.|Order the events from latest to earliest.':'Восстановите порядок от раннего события к позднему.|Ең ерте оқиғадан бастап реттеңіз.|Order the events from earliest to latest.');
          const prompt=tr((_,l)=>[question[l],...display.map((o,j)=>(j+1)+'. '+o.name[l])].join('\n'));
          const sequence=ordered.map(o=>display.indexOf(o)+1);
          if(descending)sequence.reverse();
          const [a,b,c]=sequence;
          return {prompt,choices:[[a,b,c],[c,b,a],[b,a,c],[a,c,b]].map(v=>tr(()=>v.join(' → '))),explanation:explain(ordered)};
        }
        const offset=5*g+i;
        const early=offset<25;
        const positions=early?[offset,offset+6,offset+12,offset+18]:[offset,offset-7,offset-13,offset-19];
        const options=positions.map(j=>pool[j]);
        const prompt=t(early?'Что произошло раньше остальных событий?|Қай оқиға басқаларынан бұрын болды?|Which event came first?':'Какое событие произошло последним?|Қай оқиға ең кейін болды?|Which event came last?');
        // Keep the question self-contained without repeating the four long labels.
        const arranged=shuffled(options,seed+37);
        const labels=options.map(o=>tr(()=>String(arranged.indexOf(o)+1)));
        return {prompt:tr((_,l)=>prompt[l]+'\n'+arranged.map((x,j)=>(j+1)+'. '+x.name[l]).join('\n')),choices:labels,explanation:explain([...options].sort((a,b)=>a.year-b.year))};
      }));
    }
  }
  // Each source has four labelled observations. Test two relationships
  // at once rather than repeating the existing single-clue questions.
  for(const [i,source] of cases.entries()){
    if(i%12===0)group('history',8+i/12,[
      'Находки и ремёсла|Олжалар мен қолөнер|Finds and crafts',
      'Степные культуры|Дала мәдениеттері|Steppe cultures',
      'Источники и общества|Деректер мен қоғамдар|Sources and societies',
      'От ханства до республики|Хандықтан республикаға дейін|From khanate to republic',
    ][i/12]);
    const clues=tr((_,l)=>source.passage[l].split('\n').filter(line=>line.includes(' — ')).map(x=>x.split(/ — (.*)/u)));
    const order=shuffled([0,1,2,3],(i+1)*3327);
    const pair=(a,b,side)=>tr((_,l)=>[a,b].map(j=>clues[l][j][side]).join(' / '));
    const rows=[0,1].map(mode=>{
      const [a,b,c,d]=mode?[order[2],order[3],order[0],order[1]]:order;
      const ask=t(mode?'Выберите описания в порядке указанных позиций.|Берілген ретке сай сипаттамаларды таңдаңыз.|Match the descriptions in the given order.':'Выберите две позиции в порядке описаний.|Сипаттамалар ретімен екі атауды таңдаңыз.|Select the two labels in the order described.');
      const context={title:source.title,body:source.passage};
      return {context,prompt:tr((_,l)=>source.title[l]+'. '+ask[l]+'\n1. '+clues[l][a][1-mode]+'\n2. '+clues[l][b][1-mode]),
        choices:[pair(a,b,mode),pair(b,a,mode),pair(a,c,mode),pair(d,b,mode)],
        explanation:tr((_,l)=>[a,b].map(j=>clues[l][j].slice(0,2).join(' — ')).join('\n'))};
    });
    unit(source.title,rows,{historyTopic:source.number});
  }

}

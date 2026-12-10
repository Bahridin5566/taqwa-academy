// GENERATED from content_inbox/topics/0_мой-путь — do not edit by hand.
// Regenerate with: node _gen_ridha_path_content.mjs

import 'package:taqwa_academy/features/ridha_path/data/ridha_path_catalog.dart';

/// Localized body copy for one ridha-path stage screen.
class RidhaPathStageLocalizedContent {
  const RidhaPathStageLocalizedContent({
    required this.mainMessageParagraphs,
    required this.rememberToday,
    required this.strengthenKnowledge,
    required this.reflection,
  });

  final List<String> mainMessageParagraphs;
  final List<String> rememberToday;
  final List<String> strengthenKnowledge;
  final String reflection;
}

/// Stage detail texts keyed by stage id and language code (ru/tg/uz/en).
abstract final class RidhaPathStageContentCatalog {
  static RidhaPathStageLocalizedContent? forStage({
    required String stageId,
    required String languageCode,
  }) {
    final byLang = _content[stageId];
    if (byLang == null) return null;
    return byLang[languageCode] ?? byLang['ru'];
  }

  static const Map<String, Map<String, RidhaPathStageLocalizedContent>>
  _content = {
    RidhaPathCatalog.beginWithAllah: {
      'ru': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Начни день с искреннего намерения ради Аллаха. Соверши Фаджр, помяни Аллаха и попроси Его помочь тебе прожить сегодняшний день правильно.',
          'Не стремись сделать всё сразу. Пусть первым шагом станет то, что укрепляет твою связь с Аллахом и задаёт верное направление остальным делам.',
        ],
        rememberToday: [
          'Обнови намерение и посвяти свои дозволенные дела довольству Аллаха.',
          'Соверши Фаджр вовремя.',
          'Прочитай утренние азкары.',
          'Попроси Аллаха о помощи, прямом пути и баракате в делах.',
          'Начни первое полезное дело без ненужного откладывания.',
        ],
        strengthenKnowledge: [
          'Искренность',
          'Намерение',
          'Намаз Фаджр',
          'Утренние и вечерние азкары',
          'Дуа',
          'Упование на Аллаха',
        ],
        reflection:
            'Правильное начало не гарантирует день без испытаний, но помогает встретить их с верой и упованием на Аллаха.',
      ),
      'tg': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Рӯзро бо нияти холис барои ризои Аллоҳ оғоз намо. Намози Бомдодро адо кун, Аллоҳро ёд намо ва аз Ӯ бихоҳ, ки барои дуруст гузаронидани имрӯз ба ту ёрӣ диҳад.',
          'Кӯшиш накун, ки ҳама чизро якбора анҷом диҳӣ. Бигзор қадами аввал коре бошад, ки робитаи туро бо Аллоҳ мустаҳкам намуда, ба корҳои дигарат самти дуруст диҳад.',
        ],
        rememberToday: [
          'Нияти худро нав кун ва корҳои ҳалолатро барои ризои Аллоҳ анҷом деҳ.',
          'Намози Бомдодро сари вақт адо намо.',
          'Зикрҳои саҳарро бихон.',
          'Аз Аллоҳ ёрӣ, ҳидоят ва баракат дар корҳоятро бихоҳ.',
          'Аввалин кори судмандро бе таъхири нолозим оғоз кун.',
        ],
        strengthenKnowledge: [
          'Ихлос',
          'Ният',
          'Намози Бомдод',
          'Зикрҳои саҳар ва шом',
          'Дуо',
          'Таваккул ба Аллоҳ',
        ],
        reflection:
            'Оғози дуруст рӯзи беозмоишро кафолат намедиҳад, аммо кумак мекунад, ки озмоишҳоро бо имон ва таваккул ба Аллоҳ пешвоз гирӣ.',
      ),
      'uz': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Kunni Allohning roziligi uchun ixlosli niyat bilan boshla. Bomdod namozini ado et, Allohni zikr qil va bugungi kunni to‘g‘ri o‘tkazishda Undan yordam so‘ra.',
          'Hamma narsani birdan bajarishga urinma. Birinchi qadaming Alloh bilan aloqangni mustahkamlaydigan va qolgan ishlaringga to‘g‘ri yo‘nalish beradigan amal bo‘lsin.',
        ],
        rememberToday: [
          'Niyatingni yangila va halol ishlaringni Allohning roziligi uchun bajar.',
          'Bomdod namozini o‘z vaqtida ado et.',
          'Tonggi azkorlarni o‘qi.',
          'Allohdan yordam, hidoyat va ishlaringga baraka so‘ra.',
          'Birinchi foydali ishni keraksiz ortga surmasdan boshla.',
        ],
        strengthenKnowledge: [
          'Ixlos',
          'Niyat',
          'Bomdod namozi',
          'Tonggi va kechki azkorlar',
          'Duo',
          'Allohga tavakkul',
        ],
        reflection:
            'To‘g‘ri boshlanish sinovsiz kunni kafolatlamaydi, ammo sinovlarni imon va Allohga tavakkul bilan qarshi olishga yordam beradi.',
      ),
      'en': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Begin the day with a sincere intention to seek Allah’s pleasure. Perform Fajr, remember Allah, and ask Him to help you live this day in the right way.',
          'Do not try to accomplish everything at once. Let your first step be something that strengthens your relationship with Allah and gives the rest of your day the right direction.',
        ],
        rememberToday: [
          'Renew your intention and dedicate your lawful activities to seeking Allah’s pleasure.',
          'Perform Fajr on time.',
          'Recite the morning adhkar.',
          'Ask Allah for help, guidance, and blessing in your affairs.',
          'Begin your first beneficial task without unnecessary delay.',
        ],
        strengthenKnowledge: [
          'Sincerity',
          'Intention',
          'Fajr prayer',
          'Morning and evening adhkar',
          'Du‘a',
          'Reliance upon Allah',
        ],
        reflection:
            'A sound beginning does not guarantee a day without trials, but it helps you face them with faith and reliance upon Allah.',
      ),
    },
    RidhaPathCatalog.keepObligatory: {
      'ru': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Приближение к Аллаху начинается с сохранения того, что Он сделал обязательным. Дополнительные благие дела прекрасны, но они не должны отвлекать от намазов, прав людей и других обязанностей.',
          'В течение дня возвращайся к обязательному как к основе. Не позволяй занятости, усталости или второстепенным делам постепенно вытеснить самое важное.',
        ],
        rememberToday: [
          'Береги пять обязательных намазов и старайся совершать их вовремя.',
          'Не оставляй обязательное ради необязательного.',
          'Соблюдай права родителей, семьи и других людей.',
          'Выполняй обещания, договоры и вверенные обязанности.',
          'Избегай очевидно запретного и не оправдывай нарушение занятостью.',
          'При сложном столкновении обязанностей обращайся к надёжному знающему учёному.',
        ],
        strengthenKnowledge: [
          'Пять намазов',
          'Постоянство в поклонении',
          'Права Аллаха и права людей',
          'Выполнение обещаний',
          'Аманат и ответственность',
          'Приоритет обязательного',
        ],
        reflection:
            'Не измеряй свой день количеством дополнительных дел, пока обязательное остаётся без должного внимания.',
      ),
      'tg': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Наздик шудан ба Аллоҳ аз нигоҳ доштани он чизе оғоз мешавад, ки Ӯ воҷиб гардонидааст. Корҳои иловагии нек арзишманданд, аммо набояд инсонро аз намозҳо, ҳуқуқи мардум ва дигар вазифаҳои воҷиб дур созанд.',
          'Дар давоми рӯз ба воҷиб ҳамчун асос баргард. Нагузор, ки машғулият, хастагӣ ё корҳои дуюмдараҷа муҳимтарин вазифаҳоро тадриҷан канор зананд.',
        ],
        rememberToday: [
          'Панҷ намози фарзро ҳифз кун ва кӯшиш намо онҳоро сари вақт адо намоӣ.',
          'Воҷибро ба хотири кори нафл тарк накун.',
          'Ҳуқуқи падару модар, оила ва дигар мардумро риоя намо.',
          'Ба ваъдаҳо, аҳдҳо ва вазифаҳои ба ту супурдашуда вафо кун.',
          'Аз ҳароми ошкор дурӣ ҷӯй ва машғулиятро баҳонаи гуноҳ қарор надеҳ.',
          'Ҳангоми бархӯрди мураккаби вазифаҳо ба олими боэътимоду донишманд муроҷиат намо.',
        ],
        strengthenKnowledge: [
          'Панҷ намоз',
          'Устуворӣ дар ибодат',
          'Ҳуқуқи Аллоҳ ва ҳуқуқи мардум',
          'Вафо ба ваъда',
          'Амонат ва масъулият',
          'Афзалияти воҷиб',
        ],
        reflection:
            'Рӯзи худро бо шумораи корҳои иловагӣ насанҷ, дар ҳоле ки воҷиб бе таваҷҷуҳи кофӣ мондааст.',
      ),
      'uz': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Allohga yaqinlashish U farz qilgan amallarni saqlashdan boshlanadi. Qo‘shimcha yaxshi amallar qadrli, ammo ular namozlar, odamlarning huquqlari va boshqa farz vazifalardan chalg‘itmasligi kerak.',
          'Kun davomida farz amallarga asos sifatida qaytib tur. Bandlik, charchoq yoki ikkinchi darajali ishlar eng muhim vazifalarni asta-sekin chetga surishiga yo‘l qo‘yma.',
        ],
        rememberToday: [
          'Besh vaqt farz namozni asra va ularni o‘z vaqtida ado etishga intil.',
          'Farzni nafl amal sababli tark etma.',
          'Ota-ona, oila va boshqa odamlarning huquqlariga rioya qil.',
          'Va’dalar, kelishuvlar va senga ishonib topshirilgan vazifalarni bajar.',
          'Ochiq haromdan saqlan va bandlikni gunohga bahona qilma.',
          'Vazifalar murakkab tarzda to‘qnashsa, ishonchli va ilmli olimga murojaat qil.',
        ],
        strengthenKnowledge: [
          'Besh vaqt namoz',
          'Ibodatdagi bardavomlik',
          'Allohning haqlari va odamlarning huquqlari',
          'Va’daga vafo',
          'Omonat va mas’uliyat',
          'Farzning ustuvorligi',
        ],
        reflection:
            'Farzlar yetarli e’tiborsiz qolayotgan bo‘lsa, kuningni ko‘plab qo‘shimcha amallar bilan o‘lchama.',
      ),
      'en': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Drawing closer to Allah begins with preserving what He has made obligatory. Additional good deeds are valuable, but they must not distract you from prayer, people’s rights, and your other duties.',
          'Throughout the day, return to your obligations as the foundation. Do not allow busyness, tiredness, or secondary matters to gradually displace what is most important.',
        ],
        rememberToday: [
          'Guard the five obligatory prayers and strive to perform them on time.',
          'Do not neglect an obligation for a voluntary deed.',
          'Respect the rights of parents, family members, and other people.',
          'Fulfil promises, agreements, and responsibilities entrusted to you.',
          'Avoid what is clearly prohibited and do not use busyness to excuse wrongdoing.',
          'When obligations conflict in a complex situation, consult a trustworthy and knowledgeable scholar.',
        ],
        strengthenKnowledge: [
          'The five daily prayers',
          'Consistency in worship',
          'The rights of Allah and the rights of people',
          'Fulfilling promises',
          'Trusts and responsibility',
          'Giving priority to obligations',
        ],
        reflection:
            'Do not measure your day by the number of voluntary deeds while your obligations remain neglected.',
      ),
    },
    RidhaPathCatalog.liveDignified: {
      'ru': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Поклонение не заканчивается после намаза. Честный труд, забота о семье, соблюдение договоров и достойное отношение к людям могут стать частью поклонения, если совершаются ради Аллаха дозволенным способом.',
          'Живи так, чтобы твоя вера была заметна не только в словах, но и в честности, ответственности, справедливости и хорошем нраве.',
        ],
        rememberToday: [
          'Зарабатывай только дозволенным способом.',
          'Добросовестно исполняй рабочие и учебные обязанности.',
          'Не обманывай, не присваивай чужое и не нарушай договорённости.',
          'Заботься о семье и не отдавай ей только остаток времени и сил.',
          'Выполняй обещания и возвращай долги.',
          'Береги здоровье и силы, необходимые для исполнения обязанностей.',
        ],
        strengthenKnowledge: [
          'Халяльный заработок',
          'Честность в труде',
          'Баланс семьи, работы и религии',
          'Ответственность',
          'Аманат',
          'Возвращение долгов',
          'Права семьи',
        ],
        reflection:
            'Достоинство верующего проявляется не только в том, как он поклоняется, но и в том, как он трудится, обещает, платит и обращается с людьми.',
      ),
      'tg': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Ибодат баъд аз намоз анҷом намеёбад. Меҳнати ҳалол, ғамхорӣ ба оила, риояи аҳдҳо ва муносибати шоиста бо мардум метавонанд қисми ибодат гарданд, агар барои ризои Аллоҳ ва бо роҳи ҳалол анҷом дода шаванд.',
          'Тавре зиндагӣ кун, ки имонат на танҳо дар сухан, балки дар ростқавлӣ, масъулият, адолат ва ахлоқи нек низ намоён бошад.',
        ],
        rememberToday: [
          'Танҳо бо роҳи ҳалол ризқ ба даст ор.',
          'Вазифаҳои корӣ ва таҳсилиро бо виҷдон иҷро намо.',
          'Фиреб надиҳ, моли дигаронро аз худ накун ва аҳдҳоро вайрон насоз.',
          'Ба оила ғамхорӣ кун ва ба онҳо танҳо боқимондаи вақт ва қувваатро надиҳ.',
          'Ба ваъдаҳо вафо кун ва қарзҳоро баргардон.',
          'Саломатӣ ва қувваҳои барои иҷрои вазифаҳо заруриро ҳифз намо.',
        ],
        strengthenKnowledge: [
          'Даромади ҳалол',
          'Ростқавлӣ дар меҳнат',
          'Тавозуни оила, кор ва дин',
          'Масъулият',
          'Амонат',
          'Баргардонидани қарз',
          'Ҳуқуқи оила',
        ],
        reflection:
            'Шарафи мӯъмин на танҳо дар тарзи ибодаташ, балки дар тарзи меҳнат, ваъда, пардохт ва муносибаташ бо мардум низ зоҳир мешавад.',
      ),
      'uz': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Ibodat namozdan keyin tugamaydi. Halol mehnat, oilaga g‘amxo‘rlik, kelishuvlarga rioya qilish va odamlarga munosib muomala qilish Allohning roziligi uchun halol yo‘l bilan bajarilsa, ibodatning bir qismiga aylanishi mumkin.',
          'Shunday yashaginki, imoning faqat so‘zlaringda emas, balki halolliging, mas’uliyating, adolating va yaxshi xulqingda ham ko‘rinsin.',
        ],
        rememberToday: [
          'Rizqni faqat halol yo‘l bilan top.',
          'Ish va o‘qishdagi vazifalaringni vijdonan bajar.',
          'Aldama, birovning haqqini olma va kelishuvlarni buzma.',
          'Oilangga g‘amxo‘rlik qil va ularga faqat vaqting hamda kuchingning qoldig‘ini bermagin.',
          'Va’dalaringni bajar va qarzlaringni qaytar.',
          'Vazifalaringni bajarish uchun zarur bo‘lgan salomatlik va kuchingni asra.',
        ],
        strengthenKnowledge: [
          'Halol daromad',
          'Mehnatdagi halollik',
          'Oila, ish va din o‘rtasidagi muvozanat',
          'Mas’uliyat',
          'Omonat',
          'Qarzlarni qaytarish',
          'Oila huquqlari',
        ],
        reflection:
            'Mo‘minning munosibligi faqat uning ibodatida emas, balki qanday ishlashi, va’da berishi, haq to‘lashi va odamlar bilan muomala qilishida ham namoyon bo‘ladi.',
      ),
      'en': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Worship does not end when the prayer is over. Honest work, caring for one’s family, honouring agreements, and treating people well can become part of worship when they are done lawfully for the sake of Allah.',
          'Live in such a way that your faith is visible not only in your words, but also in your honesty, responsibility, justice, and good character.',
        ],
        rememberToday: [
          'Earn only through lawful means.',
          'Carry out your work and study responsibilities conscientiously.',
          'Do not deceive, take what belongs to others, or violate agreements.',
          'Care for your family and do not give them only what remains of your time and energy.',
          'Fulfil your promises and repay your debts.',
          'Protect the health and strength you need to fulfil your responsibilities.',
        ],
        strengthenKnowledge: [
          'Lawful earnings',
          'Honesty at work',
          'Balancing family, work, and religion',
          'Responsibility',
          'Trusts',
          'Repaying debts',
          'Family rights',
        ],
        reflection:
            'A believer’s dignity is shown not only in worship, but also in how they work, promise, repay, and deal with people.',
      ),
    },
    RidhaPathCatalog.leaveGood: {
      'ru': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Не каждый день позволяет совершить большое дело, но почти каждый день даёт возможность принести кому-то пользу. Добро может проявляться в помощи, добром слове, садаке, передаче полезного знания или удержании себя от причинения вреда.',
          'Не обесценивай небольшие благие поступки. Искреннее и регулярное добро может оставить след, которого ты сам не заметишь.',
        ],
        rememberToday: [
          'Скажи хотя бы одному человеку доброе и полезное слово.',
          'Помоги тому, кому можешь помочь без причинения вреда и несправедливости.',
          'Дай посильную садаку или принеси другую пользу.',
          'Не унижай человека и не распространяй то, что может ему навредить.',
          'Проявляй хороший нрав дома, а не только перед посторонними.',
          'Не жди благодарности за каждое доброе дело.',
        ],
        strengthenKnowledge: [
          'Добрые дела',
          'Садака',
          'Помощь людям',
          'Хороший нрав',
          'Искренность',
          'Милосердие',
          'Защита языка от вреда',
        ],
        reflection:
            'Иногда самым важным добром дня становится не то, что ты сделал, а вред, от которого ты сознательно удержался.',
      ),
      'tg': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'На ҳар рӯз имкони анҷом додани кори бузургро медиҳад, аммо қариб ҳар рӯз имкони ба касе фоида расонидан вуҷуд дорад. Некӣ метавонад дар кумак, сухани хуб, садақа, расонидани дониши судманд ё худдорӣ аз зарар зоҳир гардад.',
          'Кори хурди некро беарзиш машумор. Некии холисона ва мунтазам метавонад асаре гузорад, ки худат онро набинӣ.',
        ],
        rememberToday: [
          'Ба ҳадди ақал як нафар сухани нек ва судманд бигӯ.',
          'Ба касе, ки метавонӣ, бе расонидани зарар ё беадолатӣ кумак намо.',
          'Садақаи аз уҳдаат баромадаро бидеҳ ё фоидаи дигаре расон.',
          'Касеро таҳқир накун ва чизеро, ки ба ӯ зарар мерасонад, паҳн насоз.',
          'Дар хона низ ахлоқи нек нишон деҳ, на танҳо дар назди бегонагон.',
          'Барои ҳар кори нек интизори сипос набош.',
        ],
        strengthenKnowledge: [
          'Корҳои нек',
          'Садақа',
          'Кумак ба мардум',
          'Ахлоқи нек',
          'Ихлос',
          'Меҳрубонӣ',
          'Ҳифзи забон аз зарар',
        ],
        reflection:
            'Баъзан муҳимтарин некии рӯз на корест, ки анҷом додӣ, балки зарарест, ки огоҳона аз он худдорӣ кардӣ.',
      ),
      'uz': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Har kuni katta ish qilish imkoni bo‘lmasligi mumkin, ammo deyarli har kuni kimgadir foyda yetkazish imkoniyati bor. Yaxshilik yordam, yaxshi so‘z, sadaqa, foydali bilim ulashish yoki zarar yetkazishdan o‘zingni tiyish orqali namoyon bo‘lishi mumkin.',
          'Kichik yaxshi amallarni qadrsiz deb bilma. Ixlos bilan muntazam qilingan yaxshilik sen o‘zing sezmagan izni qoldirishi mumkin.',
        ],
        rememberToday: [
          'Kamida bir kishiga yaxshi va foydali so‘z ayt.',
          'Zarar yoki adolatsizlikka sabab bo‘lmasdan yordam bera olgan kishiga yordam ber.',
          'Qo‘lingdan keladigan sadaqani ber yoki boshqa foyda yetkaz.',
          'Hech kimni tahqirlama va unga zarar yetkazadigan narsani tarqatma.',
          'Yaxshi xulqni faqat begonalar oldida emas, uyda ham ko‘rsat.',
          'Har bir yaxshiliging uchun minnatdorchilik kutma.',
        ],
        strengthenKnowledge: [
          'Yaxshi amallar',
          'Sadaqa',
          'Odamlarga yordam',
          'Yaxshi xulq',
          'Ixlos',
          'Rahm-shafqat',
          'Tilni zararli so‘zlardan saqlash',
        ],
        reflection:
            'Ba’zan kunning eng muhim yaxshiligi qilgan amaling emas, balki ongli ravishda yetkazmagan zararing bo‘ladi.',
      ),
      'en': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Not every day gives you the opportunity to perform a great deed, but almost every day gives you an opportunity to benefit someone. Goodness may take the form of help, a kind word, charity, sharing beneficial knowledge, or restraining yourself from causing harm.',
          'Do not dismiss small good deeds. Sincere and consistent goodness may leave an impact that you never personally see.',
        ],
        rememberToday: [
          'Offer at least one person a kind and beneficial word.',
          'Help someone when you can do so without causing harm or injustice.',
          'Give an affordable amount of charity or provide another form of benefit.',
          'Do not humiliate anyone or spread something that may harm them.',
          'Show good character at home, not only before strangers.',
          'Do not expect gratitude for every good deed.',
        ],
        strengthenKnowledge: [
          'Good deeds',
          'Charity',
          'Helping people',
          'Good character',
          'Sincerity',
          'Mercy',
          'Protecting the tongue from harm',
        ],
        reflection:
            'Sometimes the most important good deed of the day is not something you did, but harm you consciously chose not to cause.',
      ),
    },
    RidhaPathCatalog.returnToAllah: {
      'ru': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'День завершается, но путь к Аллаху продолжается. Вспомни Его, поблагодари за полученные милости, признай свои ошибки и попроси прощения.',
          'Самоотчёт нужен не для отчаяния и самоунижения. Он помогает увидеть, за что следует благодарить Аллаха, в чём покаяться и что постараться исправить завтра.',
        ],
        rememberToday: [
          'Прочитай вечерние азкары.',
          'Поблагодари Аллаха за конкретные милости этого дня.',
          'Попроси прощения за известные тебе грехи и упущения.',
          'Если нарушил право человека, реши, как исправить причинённый вред.',
          'Не заканчивай день злобой, высокомерием и оправданием своих ошибок.',
          'Перед сном обнови намерение стать лучше завтра.',
        ],
        strengthenKnowledge: [
          'Покаяние',
          'Вечерние азкары',
          'Благодарность Аллаху',
          'Мухасаба — самоотчёт',
          'Возмещение причинённого вреда',
          'Дуа перед сном',
          'Надежда на милость Аллаха',
        ],
        reflection:
            'Вернуться к Аллаху — не значит быть безошибочным. Это значит не упорствовать в ошибке и не терять надежду на Его милость.',
      ),
      'tg': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Рӯз ба анҷом мерасад, аммо роҳ ба сӯйи Аллоҳ идома дорад. Ӯро ёд намо, барои неъматҳои гирифтаат шукр кун, хатоҳоро эътироф намо ва омурзиш бихоҳ.',
          'Муҳосибаи нафс барои ноумедӣ ё таҳқири худ нест. Он кумак мекунад, ки бинӣ барои чӣ бояд Аллоҳро шукр кунӣ, аз чӣ тавба намоӣ ва фардо чиро ислоҳ кардан лозим аст.',
        ],
        rememberToday: [
          'Зикрҳои шомро бихон.',
          'Барои неъматҳои мушаххаси имрӯз Аллоҳро шукр намо.',
          'Барои гуноҳҳо ва ғофилиҳое, ки медонӣ, омурзиш бихоҳ.',
          'Агар ҳуқуқи касеро поймол карда бошӣ, роҳи ислоҳи зарарро муайян намо.',
          'Рӯзро бо кина, такаббур ва сафед кардани хатогиҳоят анҷом надеҳ.',
          'Пеш аз хоб нияти беҳтар шудан дар фардоро нав кун.',
        ],
        strengthenKnowledge: [
          'Тавба',
          'Зикрҳои шом',
          'Шукргузорӣ ба Аллоҳ',
          'Муҳосибаи нафс',
          'Ҷуброни зарари расондашуда',
          'Дуоҳои пеш аз хоб',
          'Умед ба раҳмати Аллоҳ',
        ],
        reflection:
            'Бозгашт ба Аллоҳ маънои бехато буданро надорад. Маънояш ин аст, ки бар хато исрор накунӣ ва аз раҳмати Ӯ ноумед нашавӣ.',
      ),
      'uz': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'Kun tugaydi, ammo Alloh tomon yo‘l davom etadi. Uni zikr qil, berilgan ne’matlar uchun shukr et, xatolaringni tan ol va mag‘firat so‘ra.',
          'Muhosaba umidsizlikka tushish yoki o‘zingni tahqirlash uchun emas. U nimaga shukr qilish, nimadan tavba etish va ertaga nimani tuzatishga intilish kerakligini ko‘rishga yordam beradi.',
        ],
        rememberToday: [
          'Kechki azkorlarni o‘qi.',
          'Bugungi kunning aniq ne’matlari uchun Allohga shukr qil.',
          'O‘zing bilgan gunoh va kamchiliklaring uchun mag‘firat so‘ra.',
          'Birovning haqqini buzgan bo‘lsang, yetkazilgan zararni qanday tuzatishni belgilab ol.',
          'Kunni gina, kibr va xatolaringni oqlash bilan yakunlama.',
          'Uxlashdan oldin ertaga yaxshiroq bo‘lish niyatingni yangila.',
        ],
        strengthenKnowledge: [
          'Tavba',
          'Kechki azkorlar',
          'Allohga shukr',
          'Muhosaba',
          'Yetkazilgan zararni qoplash',
          'Uyqudan oldingi duolar',
          'Allohning rahmatidan umid qilish',
        ],
        reflection:
            'Allohga qaytish xatosiz bo‘lish degani emas. Bu xatoda turib olmaslik va Uning rahmatidan umid uzmaslikdir.',
      ),
      'en': RidhaPathStageLocalizedContent(
        mainMessageParagraphs: [
          'The day comes to an end, but the journey toward Allah continues. Remember Him, thank Him for the blessings you received, acknowledge your mistakes, and ask for forgiveness.',
          'Self-accounting is not meant to produce despair or self-humiliation. It helps you recognise what you should thank Allah for, what requires repentance, and what you should try to correct tomorrow.',
        ],
        rememberToday: [
          'Recite the evening adhkar.',
          'Thank Allah for specific blessings you received today.',
          'Ask forgiveness for the sins and shortcomings you recognise.',
          'If you violated someone’s rights, decide how you will correct the harm.',
          'Do not end the day with resentment, arrogance, or excuses for your mistakes.',
          'Before sleeping, renew your intention to become better tomorrow.',
        ],
        strengthenKnowledge: [
          'Repentance',
          'Evening adhkar',
          'Gratitude to Allah',
          'Muhasabah — self-accounting',
          'Correcting harm caused to others',
          'Supplications before sleep',
          'Hope in Allah’s mercy',
        ],
        reflection:
            'Returning to Allah does not mean being free from mistakes. It means refusing to persist in them and never losing hope in His mercy.',
      ),
    },
  };
}

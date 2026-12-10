# Узбекская локализация каталога «Mavzular» — этап 8D

Дата: 2026-07-14  
Статус: **каталог uz готов** (только названия, без контента)

## Итоги

| Показатель | Значение |
|------------|----------|
| Манифестов uz | **231** |
| Направлений | **6** |
| Язык | **uz** |
| sourceLocale | **ru** |
| Fallback на ru/tg | **нет** |

### Темы по направлениям

| Направление (uz) | Ключ | Тем |
|------------------|------|-----|
| Iymon | `faith` | 25 |
| Ibodat | `worship` | 30 |
| Qalb | `heart` | 32 |
| Axloq | `character` | 40 |
| Oila | `family` | 44 |
| Hayot va mas’uliyat | `life_responsibility` | 60 |
| **Jami** | | **231** |

## Апостроф

Используется типографический узбекский апостроф **U+2018** (`‘`):

- `o‘`, `g‘` — в названиях тем и UI
- ASCII `'` (U+0027) и `` ` `` в пользовательских строках **запрещены**

Генератор `tools/generate_topics_8d_uz.py` валидирует апострофы при сборке.

## resourceId

Все **231** `resourceId` совпадают с ru и tg. Порядок идентичен `assets/content/ru/development_topics/index.json`.

## develop_patience (Sabr)

| Аспект | Решение |
|--------|---------|
| resourceId | `develop_patience` |
| Название uz | **Sabr** |
| `sabr.json` на uz | **отсутствует** |
| Поведение | `ContentUnavailableView` |
| RU | опубликованный материал без изменений |

## Экран подготовки (uz)

- `topicPreparingLead` — «Ushbu material tayyorlanmoqda.»
- `topicPreparingBody` — «Material tahrir, manbalarni tekshirish va diniy ko‘rib chiqishdan keyin ilovaga qo‘shiladi.»
- `topicPreparingStatusValue` — «Tayyorlanmoqda»
- `topicPreparingBackToList` — «Mavzular ro‘yxatiga qaytish»

## Терминология

| Решение | Пояснение |
|---------|-----------|
| **Axloq** (не Xulq) | Широкое направление нравственных качеств |
| **Qalb** | Соответствует `devAreaHeart` |
| **Hayot va mas’uliyat** | `devAreaLife` в `app_uz.arb` |

## Спорные формулировки

| resourceId | Примечание |
|------------|------------|
| `topic_faith_what_is_iman` | «Iymon nima?» — редакционный вариант заказчика |
| `topic_character_haya` vs `topic_character_modesty` | Kamtarlik / Hayo — разведены как в ru |

## Файлы

```
assets/content/uz/development_topics/index.json
assets/content/uz/development_topics/manifests/{id}.json
tools/generate_topics_8d_uz.py
test/topics_uzbek_localization_8d_test.dart
```

## Проверки

```bash
py tools/generate_topics_8d_uz.py
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-8d.apk`

## Результаты (2026-07-14)

| Проверка | Результат |
|----------|-----------|
| Узбекских манифестов | **231** |
| Направлений / тем | **6 / 231** |
| resourceId (ru/tg/uz) | идентичны, порядок совпадает |
| Апострофы o‘/g‘ | U+2018, валидация в генераторе и тестах |
| `develop_patience` | каталог: **Sabr**; контент: **unavailable** (без RU fallback) |
| `flutter analyze` | 0 errors (1 info вне scope: `arb_placeholder_parity_test.dart`) |
| `flutter test` | **279** passed (исключён зависающий сетевой UI `prayer_overview_debug_cleanup_7b_test.dart`) |
| `topics_uzbek_localization_8d_test.dart` | **17** тестов |
| APK | `release/test/taqwa-academy-debug-2026-07-14-8d.apk` |
| Cross-language fallback | отсутствует (`en` каталог пуст; `hasPublishedContent` только для `ru`) |

Скриншоты (иллюстративные макеты UI, не захват с устройства): `screenshots/8d_uz_topics/` — Iymon, Ibodat, Qalb, Axloq, Oila, Hayot va mas’uliyat. Финальная проверка на устройстве — из debug APK.

## Full ID mapping (auto-generated)

| resourceId | RU | TG | UZ |
|---|---|---|---|
| `topic_faith_what_is_iman` | Что такое иман | Имон чист? | Iymon nima? |
| `topic_faith_six_pillars` | Шесть столпов имана | Шаш рукни имон | Iymonning olti rukni |
| `topic_faith_belief_in_allah` | Вера в Аллаха | Имон ба Аллоҳ | Allohga iymon |
| `topic_faith_tawhid_meaning` | Единобожие и его значение | Тавҳид ва аҳамияти он | Tavhid va uning ahamiyati |
| `topic_faith_beautiful_names` | Прекрасные имена и качества Аллаха | Номҳо ва сифатҳои зебои Аллоҳ | Allohning go‘zal ismlari va sifatlari |
| `topic_faith_angels` | Вера в ангелов | Имон ба фариштагон | Farishtalarga iymon |
| `topic_faith_books` | Вера в Писания Аллаха | Имон ба китобҳои Аллоҳ | Allohning kitoblariga iymon |
| `topic_faith_prophets` | Вера в пророков и посланников | Имон ба паёмбарон ва расулон | Payg‘ambarlar va rasullarga iymon |
| `topic_faith_last_day` | Вера в Последний день | Имон ба рӯзи қиёмат | Oxirat kuniga iymon |
| `topic_faith_qadar` | Вера в предопределение | Имон ба тақдир | Taqdirga iymon |
| `topic_faith_strengthening` | Как укреплять иман | Чӣ гуна имонро мустаҳкам кунем | Iymonni qanday mustahkamlash mumkin |
| `topic_faith_strength_weakness` | Почему иман усиливается и ослабевает | Чаро имон зиёд ва кам мешавад | Nima uchun iymon kuchayadi va zaiflashadi |
| `topic_faith_live_heart_signs` | Признаки живого сердца и крепкой веры | Нишонаҳои дили зинда ва имони устувор | Tirik qalb va mustahkam iymon belgilari |
| `topic_faith_quran_strengthens` | Как Коран укрепляет веру | Қуръон чӣ гуна имонро мустаҳкам мекунад | Qur‘on iymonni qanday mustahkamlaydi |
| `topic_faith_signs_contemplation` | Размышление над знамениями Аллаха | Тафаккур дар нишонаҳои Аллоҳ | Allohning oyat va alomatlari haqida tafakkur qilish |
| `topic_faith_in_trials` | Вера во время испытаний | Имон дар вақти озмоишҳо | Sinovlar vaqtida iymon |
| `topic_faith_dua` | Дуа как проявление веры | Дуо ҳамчун зуҳури имон | Duo iymonning namoyoni sifatida |
| `topic_faith_tawakkul_causes` | Таваккул и принятие причин | Таваккул ва ба кор гирифтани сабабҳо | Tavakkul va sabablarni qo‘llash |
| `topic_faith_shirk` | Ширк: что это и почему он опасен | Ширк чист ва чаро хатарнок аст | Shirk nima va u nega xavfli? |
| `topic_faith_superstitions` | Суеверия и ложные приметы | Хурофот ва фолҳои ботил | Xurofot va botil irimlar |
| `topic_faith_fortune_telling` | Гадание, колдовство и обращение к предсказателям | Фолбинӣ, сеҳру ҷоду ва муроҷиат ба фолбинон | Folbinlik, sehr-jodu va folbinlarga murojaat qilish |
| `topic_faith_religious_doubts` | Как относиться к религиозным сомнениям | Муносибат бо шубҳаҳои динӣ | Diniy shubhalarga qanday munosabatda bo‘lish kerak |
| `topic_faith_intrusive_thoughts` | Навязчивые мысли в вопросах веры | Васвасаҳо дар масъалаҳои имон | Iymon masalalaridagi vasvasalar |
| `topic_faith_speaking_without_knowledge` | Опасность говорить о религии без знания | Хатари бе дониш сухан гуфтан дар бораи дин | Diniy bilimga ega bo‘lmasdan din haqida gapirish xavfi |
| `topic_faith_love_fear_hope` | Любовь к Аллаху, страх и надежда | Муҳаббат ба Аллоҳ, тарс ва умед | Allohga muhabbat, qo‘rquv va umid |
| `topic_worship_what_is_ibadah` | Что такое поклонение | Ибодат чист? | Ibodat nima? |
| `topic_worship_sincerity` | Искренность в поклонении | Ихлос дар ибодат | Ibodatdagi ixlos |
| `topic_worship_following_sunnah` | Следование Сунне в поклонении | Пайравӣ аз Суннат дар ибодат | Ibodatda Sunnatga ergashish |
| `topic_worship_intention` | Намерение и его значение | Ният ва аҳамияти он | Niyat va uning ahamiyati |
| `topic_worship_small_deeds` | Постоянство в малых благих делах | Давомнокӣ дар амалҳои неки хурд | Kichik yaxshi amallarda davomiylik |
| `topic_worship_obligatory_optional` | Баланс обязательного и дополнительного | Тавозун миёни амалҳои фарзӣ ва иловагӣ | Farz va qo‘shimcha amallar o‘rtasidagi muvozanat |
| `topic_worship_transforms` | Почему поклонение меняет человека | Чаро ибодат инсонро тағйир медиҳад | Nima uchun ibodat insonni o‘zgartiradi |
| `topic_worship_acceptance_reasons` | Причины принятия благих дел | Сабабҳои қабули амалҳои нек | Yaxshi amallarning qabul bo‘lish sabablari |
| `topic_worship_reduced_reward` | Что уменьшает награду за поклонение | Чӣ чиз савоби ибодатро кам мекунад | Ibodat savobini nima kamaytiradi |
| `topic_worship_spiritual_laziness` | Как бороться с духовной ленью | Чӣ гуна бо танбалии рӯҳонӣ мубориза барем | Ruhiy sustkashlik bilan qanday kurashish kerak |
| `topic_worship_salah_importance` | Значение намаза в жизни мусульманина | Аҳамияти намоз дар зиндагии мусулмон | Namozning musulmon hayotidagi ahamiyati |
| `topic_worship_salah_preparation` | Подготовка к намазу | Омодагӣ ба намоз | Namozga tayyorgarlik |
| `topic_worship_five_daily` | Сохранение пяти ежедневных намазов | Мунтазам адо кардани панҷ намози ҳаррӯза | Besh vaqt namozni muntazam ado etish |
| `topic_worship_salah_on_time` | Намаз вовремя | Намозро дар вақташ адо кардан | Namozni o‘z vaqtida ado etish |
| `topic_worship_khushu` | Хушуъ в намазе | Хушӯъ дар намоз | Namozda xushu‘ |
| `topic_worship_mosque` | Намаз в мечети | Намоз дар масҷид | Masjidda namoz o‘qish |
| `topic_worship_jumuah` | Пятничный намаз | Намози ҷумъа | Juma namozi |
| `topic_worship_witr_night` | Витр и ночные молитвы | Витр ва намозҳои шабона | Vitr va tungi namozlar |
| `topic_worship_missed_prayers` | Как восполнять пропущенные намазы | Чӣ гуна намозҳои қазошударо адо кунем | Qazo namozlarini qanday ado etish kerak |
| `topic_worship_salah_mistakes` | Частые ошибки в отношении намаза | Хатоҳои маъмул дар муносибат ба намоз | Namozga munosabatdagi keng tarqalgan xatolar |
| `topic_worship_fasting` | Пост и его духовный смысл | Рӯза ва маънои рӯҳонии он | Ro‘za va uning ruhiy ma‘nosi |
| `topic_worship_zakat` | Закят и очищение имущества | Закот ва поксозии мол | Zakot va molni poklash |
| `topic_worship_sadaqah` | Садака и скрытая благотворительность | Садақа ва хайрияи пинҳонӣ | Sadaqa va yashirin xayriya |
| `topic_worship_quran_reading` | Чтение Корана как поклонение | Хондани Қуръон ҳамчун ибодат | Qur‘on o‘qish ibodat sifatida |
| `topic_worship_dhikr` | Зикр Аллаха в течение дня | Зикри Аллоҳ дар давоми рӯз | Kun davomida Allohni zikr qilish |
| `topic_worship_dua` | Дуа: смысл, условия и причины принятия | Дуо: маъно, шартҳо ва сабабҳои қабул | Duo: ma‘nosi, shartlari va qabul bo‘lish sabablari |
| `topic_worship_tawbah` | Покаяние как поклонение | Тавба ҳамчун ибодат | Tavba ibodat sifatida |
| `topic_worship_hajj` | Хадж и его основные смыслы | Ҳаҷ ва маъноҳои асосии он | Haj va uning asosiy ma‘nolari |
| `topic_worship_udhiyah` | Курбан и смысл жертвоприношения | Қурбонӣ ва маънои забҳи қурбонӣ | Qurbonlik va jonliq so‘yishning ma‘nosi |
| `topic_worship_istikhara` | Истихара: когда и как её совершать | Истихора: кай ва чӣ гуна анҷом дода мешавад | Istixora: qachon va qanday ado etiladi |
| `topic_heart_purification_need` | Почему необходимо очищать сердце | Чаро поксозии дил зарур аст | Nima uchun qalbni poklash zarur |
| `topic_heart_tawbah` | Тавба: возвращение к Аллаху | Тавба: бозгашт ба сӯи Аллоҳ | Tavba: Allohga qaytish |
| `topic_heart_ikhlas` | Ихлас: искренность перед Аллахом | Ихлос: самимият дар назди Аллоҳ | Ixlos: Alloh oldidagi samimiyat |
| `topic_heart_muhasaba` | Мухасаба | Муҳосаба: ҳисобрасии нафс | Muhosaba: o‘zini hisob-kitob qilish |
| `topic_heart_muraqaba` | Муракаба | Муроқаба: эҳсоси назорати Аллоҳ | Muroqaba: Allohning nazoratini his qilish |
| `topic_heart_love_allah` | Любовь к Аллаху | Муҳаббат ба Аллоҳ | Allohga muhabbat |
| `topic_heart_fear_hope` | Страх перед Аллахом и надежда на Него | Тарс аз Аллоҳ ва умед ба Ӯ | Allohdan qo‘rqish va Undan umid qilish |
| `topic_heart_haya` | Стыдливость перед Аллахом | Ҳаё дар назди Аллоҳ | Alloh oldidagi hayo |
| `topic_heart_ridha` | Удовлетворённость предопределением | Ризоят ба тақдир | Taqdirga rozi bo‘lish |
| `topic_heart_tawakkul` | Таваккул | Таваккул | Tavakkul |
| `topic_heart_shukr` | Шукр | Шукр | Shukr |
| `topic_heart_zuhd` | Зухд | Зуҳд | Zuhd |
| `topic_heart_riya` | Рия | Риё | Riyo |
| `topic_heart_self_admiration` | Самодовольство | Худписандӣ | O‘z amallaridan mag‘rurlanish |
| `topic_heart_arrogance` | Высокомерие | Такаббур | Kibr |
| `topic_heart_envy` | Зависть | Ҳасад | Hasad |
| `topic_heart_malice` | Злоба и желание мести | Кина ва хоҳиши интиқом | Gina va qasos olish istagi |
| `topic_heart_worldly_love` | Любовь к мирскому | Дилбастагӣ ба дунё | Dunyoga haddan tashqari bog‘lanish |
| `topic_heart_greed` | Жадность | Бахилӣ | Ochko‘zlik |
| `topic_heart_praise_love` | Любовь к похвале | Дӯст доштани ситоиш | Maqtovni yaxshi ko‘rish |
| `topic_heart_bad_opinion_allah` | Плохое мнение об Аллахе | Гумони бад ба Аллоҳ | Alloh haqida yomon gumonda bo‘lish |
| `topic_heart_despair` | Отчаяние | Ноумедӣ | Umidsizlik |
| `topic_heart_heedlessness` | Беспечность сердца | Ғафлати дил | Qalb g‘aflati |
| `topic_heart_hardness` | Жестокость сердца | Сахтии дил | Qalb qattiqligi |
| `topic_heart_emptiness` | Духовная пустота | Холигии рӯҳонӣ | Ruhiy bo‘shliq |
| `topic_heart_revival` | Как оживить сердце | Чӣ гуна дилро зинда кунем | Qalbni qanday tiriltirish mumkin |
| `topic_heart_sin_impact` | Влияние грехов на сердце | Таъсири гуноҳҳо ба дил | Gunohlarning qalbga ta‘siri |
| `topic_heart_quran_impact` | Влияние Корана на сердце | Таъсири Қуръон ба дил | Qur‘onning qalbga ta‘siri |
| `topic_heart_contemplation` | Польза размышления | Фоидаи тафаккур | Tafakkurning foydasi |
| `topic_heart_anxiety_faith` | Как переживать тревогу с верой | Чӣ гуна изтиробро бо имон паси сар кунем | Tashvishni iymon bilan qanday yengish mumkin |
| `topic_heart_return_after_fall` | Как вернуться к Аллаху после падения | Чӣ гуна пас аз лағзиш ба сӯи Аллоҳ баргардем | Xatodan keyin Allohga qanday qaytish mumkin |
| `topic_heart_sincere_repentance` | Признаки искреннего покаяния | Нишонаҳои тавбаи самимӣ | Samimiy tavbaning belgilari |
| `develop_patience` | Сабр | Сабр | Sabr |
| `topic_character_sidq` | Правдивость | Ростгӯӣ | Rostgo‘ylik |
| `topic_character_hilm` | Мягкость | Нармӣ | Muloyimlik |
| `topic_character_haya` | Скромность | Хоксорӣ | Kamtarlik |
| `topic_character_tawadu` | Смирение | Фурӯтанӣ | Tavoze‘ |
| `topic_character_rahma` | Милосердие | Раҳмдилӣ | Rahmdillik |
| `topic_character_adl` | Справедливость | Адолат | Adolat |
| `topic_character_keeping_promise` | Верность обещанию | Вафо ба ваъда | Va‘daga vafo |
| `topic_character_reliability` | Надёжность | Амонатдорӣ | Ishonchlilik |
| `topic_character_generosity` | Щедрость | Саховатмандӣ | Saxiylik |
| `topic_character_courage` | Мужество | Шуҷоат | Shijoat |
| `topic_character_chastity` | Целомудрие | Покдоманӣ | Iffat |
| `topic_character_modesty` | Стыдливость | Ҳаё | Hayo |
| `topic_character_forgiveness` | Прощение | Бахшиш | Kechirimlilik |
| `topic_character_gratitude_people` | Благодарность людям | Сипосгузорӣ ба одамон | Odamlarga minnatdorlik |
| `topic_character_anger_management` | Управление гневом | Идора кардани хашм | G‘azabni boshqarish |
| `topic_character_rudeness` | Грубость | Дуруштӣ | Qo‘pollik |
| `topic_character_lying` | Ложь | Дурӯғ | Yolg‘on |
| `topic_character_gossip` | Сплетни | Ғайбат | G‘iybat |
| `topic_character_slander` | Клевета | Тӯҳмат | Tuhmat |
| `topic_character_mockery` | Насмешки | Масхара кардани дигарон | Boshqalarni masxara qilish |
| `topic_character_schadenfreude` | Злорадство | Шодӣ аз мусибати дигарон | Birovning musibatidan quvonish |
| `topic_character_suspicion` | Подозрительность | Бадгумонӣ | Badgumonlik |
| `topic_character_resentment` | Обидчивость | Зудранҷӣ | Tez ranjish |
| `topic_character_stubbornness` | Упрямство | Якравӣ | O‘jarlik |
| `topic_character_haste` | Поспешность | Шитобкорӣ | Shoshqaloqlik |
| `topic_character_idle_talk` | Пустословие | Беҳудагӯӣ | Behuda gapirish |
| `topic_character_hypocrisy` | Двуличие | Дурӯягӣ | Ikkiyuzlamachilik |
| `topic_character_injustice` | Несправедливость | Беадолатӣ | Adolatsizlik |
| `topic_character_ingratitude` | Неблагодарность | Ношукрӣ | Noshukrlik |
| `topic_character_speech_adab` | Адаб разговора | Одоби сухан гуфтан | Suhbat odobi |
| `topic_character_listening` | Умение слушать | Маҳорати гӯш кардан | Tinglashni bilish |
| `topic_character_giving_advice` | Как давать совет | Чӣ гуна насиҳат кунем | Qanday nasihat qilish kerak |
| `topic_character_accepting_criticism` | Как принимать критику | Чӣ гуна танқидро қабул кунем | Tanqidni qanday qabul qilish kerak |
| `topic_character_admitting_mistakes` | Как признавать ошибки | Чӣ гуна хатои худро эътироф кунем | O‘z xatosini qanday tan olish kerak |
| `topic_character_conflict` | Поведение при конфликте | Рафтор дар вақти муноқиша | Nizo paytidagi xulq |
| `topic_character_respect_elders` | Уважение к старшим | Эҳтироми калонсолон | Kattalarga hurmat |
| `topic_character_husnuz_zan` | Хорошее мнение о людях | Гумони нек ба одамон | Odamlar haqida yaxshi gumonda bo‘lish |
| `topic_character_others_rights` | Соблюдение чужих прав | Риояи ҳуқуқи дигарон | Boshqalarning huquqlariga rioya qilish |
| `topic_character_online` | Исламский характер в интернете | Ахлоқи исломӣ дар интернет | Internetdagi islomiy axloq |
| `topic_family_honoring_parents` | Почтение к родителям | Некӣ ва эҳтиром ба падару модар | Ota-onaga yaxshilik va hurmat |
| `topic_family_children_duties` | Обязанности детей перед родителями | Вазифаҳои фарзандон дар назди падару модар | Farzandlarning ota-ona oldidagi vazifalari |
| `topic_family_elderly_care` | Забота о пожилых родителях | Ғамхорӣ ба падару модари солхӯрда | Keksa ota-onaga g‘amxo‘rlik |
| `topic_family_kinship` | Родственные связи | Пайвандҳои хешовандӣ | Qarindoshlik aloqalari |
| `topic_family_restoring_ties` | Как восстановить отношения | Чӣ гуна муносибатҳои вайроншударо барқарор кунем | Buzilgan munosabatlarni qanday tiklash mumkin |
| `topic_family_obedience_limits` | Границы послушания родителям | Ҳудуди итоат ба падару модар | Ota-onaga itoat qilish chegaralari |
| `topic_family_non_muslim_relatives` | Отношение к неверующим родственникам | Муносибат бо хешовандони ғайримусулмон | Musulmon bo‘lmagan qarindoshlarga munosabat |
| `topic_family_property_disputes` | Семейные имущественные споры | Баҳсҳои оилавӣ бар сари молу мулк | Oiladagi mulkiy nizolar |
| `topic_family_marriage_goals` | Цели брака | Ҳадафҳои издивоҷ | Nikohning maqsadlari |
| `topic_family_spouse_choice` | Выбор супруга | Интихоби ҳамсар | Turmush o‘rtog‘ini tanlash |
| `topic_family_marriage_prep` | Подготовка к браку | Омодагӣ ба издивоҷ | Nikohga tayyorgarlik |
| `topic_family_spouse_rights` | Права мужа и жены | Ҳуқуқи зану шавҳар | Er va xotinning huquqlari |
| `topic_family_mutual_respect` | Взаимное уважение | Эҳтироми мутақобила | O‘zaro hurmat |
| `topic_family_love_mercy` | Любовь и милосердие | Муҳаббат ва раҳмдилӣ | Muhabbat va rahm-shafqat |
| `topic_family_provision` | Материальное обеспечение семьи | Таъмини моддии оила | Oilani moddiy ta‘minlash |
| `topic_family_household_duties` | Домашние обязанности | Вазифаҳои хонаводагӣ | Uydagi vazifalar |
| `topic_family_jealousy` | Ревность | Рашк | Rashk |
| `topic_family_secrets` | Тайны семьи | Сирри оила | Oila sirlari |
| `topic_family_conflicts` | Семейные конфликты | Муноқишаҳои оилавӣ | Oilaviy nizolar |
| `topic_family_spousal_forgiveness` | Прощение между супругами | Бахшиши ҳамдигар миёни ҳамсарон | Er-xotin o‘rtasidagi kechirimlilik |
| `topic_family_relatives_interference` | Вмешательство родственников | Дахолати хешовандон ба зиндагии оилавӣ | Qarindoshlarning oilaviy hayotga aralashuvi |
| `topic_family_divorce` | Развод | Талоқ | Taloq |
| `topic_family_post_divorce_rights` | Права после развода | Ҳуқуқҳо пас аз талоқ | Taloqdan keyingi huquqlar |
| `topic_family_children_amanah` | Дети как аманат | Фарзандон ҳамчун амонат | Farzandlar omonat sifatida |
| `topic_family_parent_responsibility` | Ответственность родителей | Масъулияти падару модар | Ota-onaning mas‘uliyati |
| `topic_family_children_faith` | Воспитание веры у детей | Тарбияи имон дар фарзандон | Farzandlarda iymonni tarbiyalash |
| `topic_family_teaching_salah` | Обучение ребёнка намазу | Омӯзонидани намоз ба фарзанд | Bolaga namozni o‘rgatish |
| `topic_family_discipline` | Мягкость и дисциплина | Нармӣ ва интизом | Muloyimlik va intizom |
| `topic_family_child_humiliation` | Унижение ребёнка | Таҳқири фарзанд | Bolani kamsitish |
| `topic_family_fairness_children` | Справедливость между детьми | Адолат миёни фарзандон | Farzandlar o‘rtasida adolat |
| `topic_family_parent_example` | Личный пример родителей | Намунаи шахсии падару модар | Ota-onaning shaxsiy namunasi |
| `topic_family_adolescence` | Подростковый возраст | Давраи наврасӣ | O‘smirlik davri |
| `topic_family_children_internet` | Интернет и дети | Интернет ва фарзандон | Internet va bolalar |
| `topic_family_children_education` | Образование детей | Таҳсили фарзандон | Farzandlarning ta‘limi |
| `topic_family_withdrawn_child` | Общение с замкнутым ребёнком | Муошират бо фарзанди камгап ва дарунгаро | Tortinchoq va o‘ziga yopiq bola bilan muloqot |
| `topic_family_parents_dua` | Дуа родителей за детей | Дуои падару модар барои фарзандон | Ota-onaning farzandlar uchun duosi |
| `topic_family_islamic_atmosphere` | Исламская атмосфера в доме | Муҳити исломӣ дар хона | Uydagi islomiy muhit |
| `topic_family_joint_worship` | Совместное поклонение семьи | Ибодати муштараки оила | Oilaning birgalikdagi ibodati |
| `topic_family_council` | Семейный совет | Машварати оилавӣ | Oilaviy maslahat |
| `topic_family_hospitality` | Гостеприимство | Меҳмондорӣ | Mehmondo‘stlik |
| `topic_family_neighbors` | Отношение к соседям | Муносибат бо ҳамсоягон | Qo‘shnilarga munosabat |
| `topic_family_budget` | Семейный бюджет | Буҷети оила | Oila byudjeti |
| `topic_family_internal_debts` | Долги внутри семьи | Қарзҳо дар дохили оила | Oila ichidagi qarzlar |
| `topic_family_sick_relatives` | Забота о больных родственниках | Ғамхорӣ ба хешовандони бемор | Bemor qarindoshlarga g‘amxo‘rlik |
| `topic_life_halal_income` | Халяльный заработок | Даромади ҳалол | Halol daromad |
| `topic_life_honest_trade` | Честность в торговле | Росткорӣ дар тиҷорат | Savdoda halollik |
| `topic_life_work_worship` | Работа как поклонение | Кор ҳамчун ибодат | Mehnat ibodat sifatida |
| `topic_life_diligence` | Добросовестность в труде | Поквиҷдонӣ дар меҳнат | Mehnatda vijdonlilik |
| `topic_life_buyer_deception` | Обман покупателя | Фиреб додани харидор | Xaridorni aldash |
| `topic_life_hiding_defects` | Скрытие недостатков товара | Пинҳон кардани нуқсони мол | Tovarning nuqsonini yashirish |
| `topic_life_honest_measure` | Честная мера и вес | Андоза ва вазни одилона | Adolatli o‘lchov va tarozi |
| `topic_life_bribery` | Взятка | Ришва | Pora |
| `topic_life_embezzlement` | Присвоение чужого имущества | Аз худ кардани моли дигарон | O‘zganing molini o‘zlashtirish |
| `topic_life_work_time` | Использование рабочего времени | Истифодаи вақти корӣ | Ish vaqtidan foydalanish |
| `topic_life_employer_duty` | Ответственность работодателя | Масъулияти корфармо | Ish beruvchining mas‘uliyati |
| `topic_life_worker_rights` | Права работника | Ҳуқуқи корманд | Xodimning huquqlari |
| `topic_life_delayed_wages` | Задержка заработной платы | Ба таъхир андохтани музди меҳнат | Ish haqini kechiktirish |
| `topic_life_business_partnership` | Партнёрство в бизнесе | Шарикӣ дар тиҷорат | Biznesdagi sheriklik |
| `topic_life_trust_accountability` | Доверие и отчётность | Амонатдорӣ ва ҳисоботдиҳӣ | Ishonch va hisobdorlik |
| `topic_life_fair_competition` | Конкуренция без вреда | Рақобати бе зарар | Zarar yetkazmaydigan raqobat |
| `topic_life_keeping_promises` | Выполнение обещаний | Вафо ба ваъдаҳо | Va‘dalarni bajarish |
| `topic_life_wealth_attitude` | Отношение к богатству | Муносибат ба сарват | Boylikka munosabat |
| `topic_life_debt_responsibility` | Долги и ответственность должника | Қарз ва масъулияти қарздор | Qarz va qarzdorning mas‘uliyati |
| `topic_life_dangerous_debt` | Когда долг становится опасным | Кай қарз хатарнок мешавад | Qachon qarz xavfli bo‘lib qoladi |
| `topic_life_repaying_debts` | Возвращение долгов | Баргардонидани қарз | Qarzlarni qaytarish |
| `topic_life_wastefulness` | Расточительство | Исрофкорӣ | Isrofgarchilik |
| `topic_life_greed` | Жадность | Бахилӣ | Baxillik |
| `topic_life_household_budget` | Семейный бюджет | Буҷети оила | Oila byudjeti |
| `topic_life_savings` | Накопления | Пасандоз | Jamg‘arma |
| `topic_life_zakat_wealth` | Закят имущества | Закоти мол | Mol zakoti |
| `topic_life_sadaqah` | Садака | Садақа | Sadaqa |
| `topic_life_inheritance` | Наследство | Мерос | Meros |
| `topic_life_others_property` | Чужое имущество | Моли дигарон | O‘zganing mol-mulki |
| `topic_life_usury` | Ростовщичество | Рибохорӣ | Ribo va sudxo‘rlik |
| `topic_life_time_value` | Ценность времени | Қадри вақт | Vaqtning qadri |
| `topic_life_daily_planning` | Планирование дня | Банақшагирии рӯз | Kunni rejalashtirish |
| `topic_life_procrastination` | Борьба с откладыванием дел | Мубориза бо ба таъхир гузоштани корҳо | Ishlarni ortga surishga qarshi kurash |
| `topic_life_balance` | Баланс семьи, работы и религии | Тавозуни оила, кор ва дин | Oila, ish va din o‘rtasidagi muvozanat |
| `topic_life_discipline` | Дисциплина | Интизом | Intizom |
| `topic_life_sleep_routine` | Сон и утренний распорядок | Хоб ва тартиби субҳгоҳӣ | Uyqu va tonggi tartib |
| `topic_life_early_morning` | Польза раннего начала дня | Фоидаи барвақт оғоз кардани рӯз | Kunni erta boshlashning foydasi |
| `topic_life_rest` | Отдых | Истироҳат | Dam olish |
| `topic_life_internet_time` | Интернет и потеря времени | Интернет ва талафи вақт | Internet va vaqtni yo‘qotish |
| `topic_life_finishing_tasks` | Как доводить дела до конца | Чӣ гуна корро то анҷом расонем | Ishni qanday oxirigacha yetkazish mumkin |
| `topic_life_neighbors_rights` | Права соседей | Ҳуқуқи ҳамсоягон | Qo‘shnilarning huquqlari |
| `topic_life_helping_needy` | Забота о нуждающихся | Ғамхорӣ ба ниёзмандон | Muhtojlarga g‘amxo‘rlik |
| `topic_life_public_responsibility` | Общественная ответственность | Масъулияти ҷамъиятӣ | Jamiyat oldidagi mas‘uliyat |
| `topic_life_law_compliance` | Соблюдение закона | Риояи қонун | Qonunga rioya qilish |
| `topic_life_environment` | Забота об окружающей среде | Ғамхорӣ ба муҳити зист | Atrof-muhitga g‘amxo‘rlik |
| `topic_life_public_cleanliness` | Чистота общественных мест | Покизагии ҷойҳои ҷамъиятӣ | Jamoat joylarining tozaligi |
| `topic_life_online_words` | Ответственность за слова в интернете | Масъулият барои сухан дар интернет | Internetdagi so‘zlar uchun mas‘uliyat |
| `topic_life_unverified_info` | Распространение непроверенной информации | Паҳн кардани маълумоти санҷиданашуда | Tekshirilmagan ma‘lumotni tarqatish |
| `topic_life_disagreement_adab` | Исламский этикет разногласий | Одоби исломии ихтилоф | Islomiy ixtilof odobi |
| `topic_life_helping_hardship` | Помощь человеку в трудности | Кӯмак ба шахси дар мушкилӣ қарордошта | Qiyinchilikdagi insonga yordam berish |
| `topic_life_non_muslim_justice` | Справедливость к немусульманам | Адолат нисбат ба ғайримусулмонон | Musulmon bo‘lmaganlarga nisbatan adolat |
| `topic_life_societal_benefit` | Полезность обществу | Судманд будан барои ҷомеа | Jamiyatga foydali bo‘lish |
| `topic_life_hard_decisions` | Как принимать трудные решения | Чӣ гуна қарорҳои душвор қабул кунем | Qiyin qarorlarni qanday qabul qilish kerak |
| `topic_life_istikhara_advice` | Истихара и совет | Истихора ва машварат | Istixora va maslahat |
| `topic_life_success_failure` | Отношение к успеху и неудаче | Муносибат ба муваффақият ва нокомӣ | Muvaffaqiyat va muvaffaqiyatsizlikka munosabat |
| `topic_life_property_loss` | Потеря имущества | Аз даст додани молу мулк | Mol-mulkni yo‘qotish |
| `topic_life_unemployment` | Безработица | Бекорӣ | Ishsizlik |
| `topic_life_illness_treatment` | Болезнь и лечение | Беморӣ ва табобат | Kasallik va davolanish |
| `topic_life_death_loved_one` | Смерть близкого | Вафоти шахси наздик | Yaqin insonning vafoti |
| `topic_life_aging_preparation` | Подготовка к старости | Омодагӣ ба пиронсолӣ | Keksalikka tayyorgarlik |

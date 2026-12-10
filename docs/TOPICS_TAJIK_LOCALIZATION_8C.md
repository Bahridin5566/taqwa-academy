# Таджикская локализация каталога «Мавзӯъҳо» — этап 8C

Дата: 2026-07-14  
Статус: **каталог tg готов** (только названия, без контента)

## Итоги

| Показатель | Значение |
|------------|----------|
| Манифестов tg | **231** |
| Направлений | **6** |
| Язык | **tg** |
| sourceLocale | **ru** |
| Fallback на русский | **нет** |

### Темы по направлениям

| Направление (tg) | Ключ | Тем |
|------------------|------|-----|
| Имон | `faith` | 25 |
| Ибодат | `worship` | 30 |
| Дил | `heart` | 32 |
| Ахлоқ | `character` | 40 |
| Оила | `family` | 44 |
| Зиндагӣ ва масъулият | `life_responsibility` | 60 |
| **Ҳамагӣ** | | **231** |

## resourceId

Все **231** `resourceId` совпадают с русским каталогом. Ни один ID не изменён, не добавлен и не удалён. Порядок `sortOrder` / `globalSortOrder` идентичен `assets/content/ru/development_topics/index.json`.

## Статусы манифестов (230 preparing + develop_patience)

```json
{
  "sourceLocale": "ru",
  "locale": "tg",
  "authoringStatus": "preparing",
  "contentReviewStatus": "notStarted",
  "religiousReviewStatus": "notStarted",
  "translationStatus": "reviewed",
  "publicationStatus": "preparing"
}
```

Русские манифесты **не изменялись**.

## develop_patience (Сабр)

| Аспект | Решение |
|--------|---------|
| resourceId | `develop_patience` (без изменений) |
| Название tg | «Сабр» |
| `assets/content/tg/development_topics/sabr.json` | **отсутствует** |
| Поведение на tg | `ContentUnavailableView` — **не** русский fallback |
| RU | по-прежнему опубликованный `sabr.json` |

## Экран подготовки (tg)

Строки `app_tg.arb`:

- `topicPreparingLead` — «Ин мавод дар ҳоли омодасозӣ аст.»
- `topicPreparingBody` — «Мавод пас аз таҳрир, санҷиши манбаъҳо ва баррасии динӣ ба барнома илова карда мешавад.»
- `topicPreparingStatusLabel` — «Мақом»
- `topicPreparingStatusValue` — «Дар ҳоли омодасозӣ»
- `topicPreparingBackToList` — «Бозгашт ба рӯйхати мавзӯъҳо»

Русский текст в UI tg **не показывается**.

## Терминология

| Термин | Решение |
|--------|---------|
| Имон / Ибодат / Дил / Ахлоқ / Оила | Соответствуют `devArea*` в `app_tg.arb` |
| Таваккул, Тавба, Ихлос | Транслитерация, устоявшаяся в tg ARB |
| Қуръон | Таджикская орфография (не «Коран») |
| Намоз | Вместо «салят» в пользовательских названиях |

## Спорные переводы

| resourceId | RU | TG | Примечание |
|------------|----|----|------------|
| `topic_faith_what_is_iman` | Что такое иман | Имон чист? | Редакционный вариант заказчика |
| `topic_character_haya` | Скромность | Хоксорӣ | Отдельно от `topic_character_modesty` → «Ҳаё» |
| `topic_family_honoring_parents` | Почтение к родителям | Некӣ ва эҳтиром ба падару модар | Расширенный вариант |

## Файлы

```
assets/content/tg/development_topics/index.json
assets/content/tg/development_topics/manifests/{id}.json
tools/generate_topics_8c_tg.py
lib/features/development/data/topics_catalog_service.dart
test/topics_tajik_localization_8c_test.dart
```

## Проверки

```bash
py tools/generate_topics_8c_tg.py
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-8c.apk`

## Результаты проверок (2026-07-14)

| Проверка | Результат |
|----------|-----------|
| `flutter gen-l10n` | OK |
| `dart format .` | OK |
| `flutter analyze` | OK (1 info) |
| `flutter test` (8C + regression) | **13** новых тестов 8C — все passed |
| `flutter build apk --debug` | OK |

Полный `flutter test`: **272** теста (259 + 13 новых 8C). Widget-тест prayer overview может зависать в CI из‑за сетевых вызовов prayer API (до 8C).

## Full ID mapping (auto-generated)

| resourceId | RU | TG |
|---|---|---|
| `topic_faith_what_is_iman` | Что такое иман | Имон чист? |
| `topic_faith_six_pillars` | Шесть столпов имана | Шаш рукни имон |
| `topic_faith_belief_in_allah` | Вера в Аллаха | Имон ба Аллоҳ |
| `topic_faith_tawhid_meaning` | Единобожие и его значение | Тавҳид ва аҳамияти он |
| `topic_faith_beautiful_names` | Прекрасные имена и качества Аллаха | Номҳо ва сифатҳои зебои Аллоҳ |
| `topic_faith_angels` | Вера в ангелов | Имон ба фариштагон |
| `topic_faith_books` | Вера в Писания Аллаха | Имон ба китобҳои Аллоҳ |
| `topic_faith_prophets` | Вера в пророков и посланников | Имон ба паёмбарон ва расулон |
| `topic_faith_last_day` | Вера в Последний день | Имон ба рӯзи қиёмат |
| `topic_faith_qadar` | Вера в предопределение | Имон ба тақдир |
| `topic_faith_strengthening` | Как укреплять иман | Чӣ гуна имонро мустаҳкам кунем |
| `topic_faith_strength_weakness` | Почему иман усиливается и ослабевает | Чаро имон зиёд ва кам мешавад |
| `topic_faith_live_heart_signs` | Признаки живого сердца и крепкой веры | Нишонаҳои дили зинда ва имони устувор |
| `topic_faith_quran_strengthens` | Как Коран укрепляет веру | Қуръон чӣ гуна имонро мустаҳкам мекунад |
| `topic_faith_signs_contemplation` | Размышление над знамениями Аллаха | Тафаккур дар нишонаҳои Аллоҳ |
| `topic_faith_in_trials` | Вера во время испытаний | Имон дар вақти озмоишҳо |
| `topic_faith_dua` | Дуа как проявление веры | Дуо ҳамчун зуҳури имон |
| `topic_faith_tawakkul_causes` | Таваккул и принятие причин | Таваккул ва ба кор гирифтани сабабҳо |
| `topic_faith_shirk` | Ширк: что это и почему он опасен | Ширк чист ва чаро хатарнок аст |
| `topic_faith_superstitions` | Суеверия и ложные приметы | Хурофот ва фолҳои ботил |
| `topic_faith_fortune_telling` | Гадание, колдовство и обращение к предсказателям | Фолбинӣ, сеҳру ҷоду ва муроҷиат ба фолбинон |
| `topic_faith_religious_doubts` | Как относиться к религиозным сомнениям | Муносибат бо шубҳаҳои динӣ |
| `topic_faith_intrusive_thoughts` | Навязчивые мысли в вопросах веры | Васвасаҳо дар масъалаҳои имон |
| `topic_faith_speaking_without_knowledge` | Опасность говорить о религии без знания | Хатари бе дониш сухан гуфтан дар бораи дин |
| `topic_faith_love_fear_hope` | Любовь к Аллаху, страх и надежда | Муҳаббат ба Аллоҳ, тарс ва умед |
| `topic_worship_what_is_ibadah` | Что такое поклонение | Ибодат чист? |
| `topic_worship_sincerity` | Искренность в поклонении | Ихлос дар ибодат |
| `topic_worship_following_sunnah` | Следование Сунне в поклонении | Пайравӣ аз Суннат дар ибодат |
| `topic_worship_intention` | Намерение и его значение | Ният ва аҳамияти он |
| `topic_worship_small_deeds` | Постоянство в малых благих делах | Давомнокӣ дар амалҳои неки хурд |
| `topic_worship_obligatory_optional` | Баланс обязательного и дополнительного | Тавозун миёни амалҳои фарзӣ ва иловагӣ |
| `topic_worship_transforms` | Почему поклонение меняет человека | Чаро ибодат инсонро тағйир медиҳад |
| `topic_worship_acceptance_reasons` | Причины принятия благих дел | Сабабҳои қабули амалҳои нек |
| `topic_worship_reduced_reward` | Что уменьшает награду за поклонение | Чӣ чиз савоби ибодатро кам мекунад |
| `topic_worship_spiritual_laziness` | Как бороться с духовной ленью | Чӣ гуна бо танбалии рӯҳонӣ мубориза барем |
| `topic_worship_salah_importance` | Значение намаза в жизни мусульманина | Аҳамияти намоз дар зиндагии мусулмон |
| `topic_worship_salah_preparation` | Подготовка к намазу | Омодагӣ ба намоз |
| `topic_worship_five_daily` | Сохранение пяти ежедневных намазов | Мунтазам адо кардани панҷ намози ҳаррӯза |
| `topic_worship_salah_on_time` | Намаз вовремя | Намозро дар вақташ адо кардан |
| `topic_worship_khushu` | Хушуъ в намазе | Хушӯъ дар намоз |
| `topic_worship_mosque` | Намаз в мечети | Намоз дар масҷид |
| `topic_worship_jumuah` | Пятничный намаз | Намози ҷумъа |
| `topic_worship_witr_night` | Витр и ночные молитвы | Витр ва намозҳои шабона |
| `topic_worship_missed_prayers` | Как восполнять пропущенные намазы | Чӣ гуна намозҳои қазошударо адо кунем |
| `topic_worship_salah_mistakes` | Частые ошибки в отношении намаза | Хатоҳои маъмул дар муносибат ба намоз |
| `topic_worship_fasting` | Пост и его духовный смысл | Рӯза ва маънои рӯҳонии он |
| `topic_worship_zakat` | Закят и очищение имущества | Закот ва поксозии мол |
| `topic_worship_sadaqah` | Садака и скрытая благотворительность | Садақа ва хайрияи пинҳонӣ |
| `topic_worship_quran_reading` | Чтение Корана как поклонение | Хондани Қуръон ҳамчун ибодат |
| `topic_worship_dhikr` | Зикр Аллаха в течение дня | Зикри Аллоҳ дар давоми рӯз |
| `topic_worship_dua` | Дуа: смысл, условия и причины принятия | Дуо: маъно, шартҳо ва сабабҳои қабул |
| `topic_worship_tawbah` | Покаяние как поклонение | Тавба ҳамчун ибодат |
| `topic_worship_hajj` | Хадж и его основные смыслы | Ҳаҷ ва маъноҳои асосии он |
| `topic_worship_udhiyah` | Курбан и смысл жертвоприношения | Қурбонӣ ва маънои забҳи қурбонӣ |
| `topic_worship_istikhara` | Истихара: когда и как её совершать | Истихора: кай ва чӣ гуна анҷом дода мешавад |
| `topic_heart_purification_need` | Почему необходимо очищать сердце | Чаро поксозии дил зарур аст |
| `topic_heart_tawbah` | Тавба: возвращение к Аллаху | Тавба: бозгашт ба сӯи Аллоҳ |
| `topic_heart_ikhlas` | Ихлас: искренность перед Аллахом | Ихлос: самимият дар назди Аллоҳ |
| `topic_heart_muhasaba` | Мухасаба | Муҳосаба: ҳисобрасии нафс |
| `topic_heart_muraqaba` | Муракаба | Муроқаба: эҳсоси назорати Аллоҳ |
| `topic_heart_love_allah` | Любовь к Аллаху | Муҳаббат ба Аллоҳ |
| `topic_heart_fear_hope` | Страх перед Аллахом и надежда на Него | Тарс аз Аллоҳ ва умед ба Ӯ |
| `topic_heart_haya` | Стыдливость перед Аллахом | Ҳаё дар назди Аллоҳ |
| `topic_heart_ridha` | Удовлетворённость предопределением | Ризоят ба тақдир |
| `topic_heart_tawakkul` | Таваккул | Таваккул |
| `topic_heart_shukr` | Шукр | Шукр |
| `topic_heart_zuhd` | Зухд | Зуҳд |
| `topic_heart_riya` | Рия | Риё |
| `topic_heart_self_admiration` | Самодовольство | Худписандӣ |
| `topic_heart_arrogance` | Высокомерие | Такаббур |
| `topic_heart_envy` | Зависть | Ҳасад |
| `topic_heart_malice` | Злоба и желание мести | Кина ва хоҳиши интиқом |
| `topic_heart_worldly_love` | Любовь к мирскому | Дилбастагӣ ба дунё |
| `topic_heart_greed` | Жадность | Бахилӣ |
| `topic_heart_praise_love` | Любовь к похвале | Дӯст доштани ситоиш |
| `topic_heart_bad_opinion_allah` | Плохое мнение об Аллахе | Гумони бад ба Аллоҳ |
| `topic_heart_despair` | Отчаяние | Ноумедӣ |
| `topic_heart_heedlessness` | Беспечность сердца | Ғафлати дил |
| `topic_heart_hardness` | Жестокость сердца | Сахтии дил |
| `topic_heart_emptiness` | Духовная пустота | Холигии рӯҳонӣ |
| `topic_heart_revival` | Как оживить сердце | Чӣ гуна дилро зинда кунем |
| `topic_heart_sin_impact` | Влияние грехов на сердце | Таъсири гуноҳҳо ба дил |
| `topic_heart_quran_impact` | Влияние Корана на сердце | Таъсири Қуръон ба дил |
| `topic_heart_contemplation` | Польза размышления | Фоидаи тафаккур |
| `topic_heart_anxiety_faith` | Как переживать тревогу с верой | Чӣ гуна изтиробро бо имон паси сар кунем |
| `topic_heart_return_after_fall` | Как вернуться к Аллаху после падения | Чӣ гуна пас аз лағзиш ба сӯи Аллоҳ баргардем |
| `topic_heart_sincere_repentance` | Признаки искреннего покаяния | Нишонаҳои тавбаи самимӣ |
| `develop_patience` | Сабр | Сабр |
| `topic_character_sidq` | Правдивость | Ростгӯӣ |
| `topic_character_hilm` | Мягкость | Нармӣ |
| `topic_character_haya` | Скромность | Хоксорӣ |
| `topic_character_tawadu` | Смирение | Фурӯтанӣ |
| `topic_character_rahma` | Милосердие | Раҳмдилӣ |
| `topic_character_adl` | Справедливость | Адолат |
| `topic_character_keeping_promise` | Верность обещанию | Вафо ба ваъда |
| `topic_character_reliability` | Надёжность | Амонатдорӣ |
| `topic_character_generosity` | Щедрость | Саховатмандӣ |
| `topic_character_courage` | Мужество | Шуҷоат |
| `topic_character_chastity` | Целомудрие | Покдоманӣ |
| `topic_character_modesty` | Стыдливость | Ҳаё |
| `topic_character_forgiveness` | Прощение | Бахшиш |
| `topic_character_gratitude_people` | Благодарность людям | Сипосгузорӣ ба одамон |
| `topic_character_anger_management` | Управление гневом | Идора кардани хашм |
| `topic_character_rudeness` | Грубость | Дуруштӣ |
| `topic_character_lying` | Ложь | Дурӯғ |
| `topic_character_gossip` | Сплетни | Ғайбат |
| `topic_character_slander` | Клевета | Тӯҳмат |
| `topic_character_mockery` | Насмешки | Масхара кардани дигарон |
| `topic_character_schadenfreude` | Злорадство | Шодӣ аз мусибати дигарон |
| `topic_character_suspicion` | Подозрительность | Бадгумонӣ |
| `topic_character_resentment` | Обидчивость | Зудранҷӣ |
| `topic_character_stubbornness` | Упрямство | Якравӣ |
| `topic_character_haste` | Поспешность | Шитобкорӣ |
| `topic_character_idle_talk` | Пустословие | Беҳудагӯӣ |
| `topic_character_hypocrisy` | Двуличие | Дурӯягӣ |
| `topic_character_injustice` | Несправедливость | Беадолатӣ |
| `topic_character_ingratitude` | Неблагодарность | Ношукрӣ |
| `topic_character_speech_adab` | Адаб разговора | Одоби сухан гуфтан |
| `topic_character_listening` | Умение слушать | Маҳорати гӯш кардан |
| `topic_character_giving_advice` | Как давать совет | Чӣ гуна насиҳат кунем |
| `topic_character_accepting_criticism` | Как принимать критику | Чӣ гуна танқидро қабул кунем |
| `topic_character_admitting_mistakes` | Как признавать ошибки | Чӣ гуна хатои худро эътироф кунем |
| `topic_character_conflict` | Поведение при конфликте | Рафтор дар вақти муноқиша |
| `topic_character_respect_elders` | Уважение к старшим | Эҳтироми калонсолон |
| `topic_character_husnuz_zan` | Хорошее мнение о людях | Гумони нек ба одамон |
| `topic_character_others_rights` | Соблюдение чужих прав | Риояи ҳуқуқи дигарон |
| `topic_character_online` | Исламский характер в интернете | Ахлоқи исломӣ дар интернет |
| `topic_family_honoring_parents` | Почтение к родителям | Некӣ ва эҳтиром ба падару модар |
| `topic_family_children_duties` | Обязанности детей перед родителями | Вазифаҳои фарзандон дар назди падару модар |
| `topic_family_elderly_care` | Забота о пожилых родителях | Ғамхорӣ ба падару модари солхӯрда |
| `topic_family_kinship` | Родственные связи | Пайвандҳои хешовандӣ |
| `topic_family_restoring_ties` | Как восстановить отношения | Чӣ гуна муносибатҳои вайроншударо барқарор кунем |
| `topic_family_obedience_limits` | Границы послушания родителям | Ҳудуди итоат ба падару модар |
| `topic_family_non_muslim_relatives` | Отношение к неверующим родственникам | Муносибат бо хешовандони ғайримусулмон |
| `topic_family_property_disputes` | Семейные имущественные споры | Баҳсҳои оилавӣ бар сари молу мулк |
| `topic_family_marriage_goals` | Цели брака | Ҳадафҳои издивоҷ |
| `topic_family_spouse_choice` | Выбор супруга | Интихоби ҳамсар |
| `topic_family_marriage_prep` | Подготовка к браку | Омодагӣ ба издивоҷ |
| `topic_family_spouse_rights` | Права мужа и жены | Ҳуқуқи зану шавҳар |
| `topic_family_mutual_respect` | Взаимное уважение | Эҳтироми мутақобила |
| `topic_family_love_mercy` | Любовь и милосердие | Муҳаббат ва раҳмдилӣ |
| `topic_family_provision` | Материальное обеспечение семьи | Таъмини моддии оила |
| `topic_family_household_duties` | Домашние обязанности | Вазифаҳои хонаводагӣ |
| `topic_family_jealousy` | Ревность | Рашк |
| `topic_family_secrets` | Тайны семьи | Сирри оила |
| `topic_family_conflicts` | Семейные конфликты | Муноқишаҳои оилавӣ |
| `topic_family_spousal_forgiveness` | Прощение между супругами | Бахшиши ҳамдигар миёни ҳамсарон |
| `topic_family_relatives_interference` | Вмешательство родственников | Дахолати хешовандон ба зиндагии оилавӣ |
| `topic_family_divorce` | Развод | Талоқ |
| `topic_family_post_divorce_rights` | Права после развода | Ҳуқуқҳо пас аз талоқ |
| `topic_family_children_amanah` | Дети как аманат | Фарзандон ҳамчун амонат |
| `topic_family_parent_responsibility` | Ответственность родителей | Масъулияти падару модар |
| `topic_family_children_faith` | Воспитание веры у детей | Тарбияи имон дар фарзандон |
| `topic_family_teaching_salah` | Обучение ребёнка намазу | Омӯзонидани намоз ба фарзанд |
| `topic_family_discipline` | Мягкость и дисциплина | Нармӣ ва интизом |
| `topic_family_child_humiliation` | Унижение ребёнка | Таҳқири фарзанд |
| `topic_family_fairness_children` | Справедливость между детьми | Адолат миёни фарзандон |
| `topic_family_parent_example` | Личный пример родителей | Намунаи шахсии падару модар |
| `topic_family_adolescence` | Подростковый возраст | Давраи наврасӣ |
| `topic_family_children_internet` | Интернет и дети | Интернет ва фарзандон |
| `topic_family_children_education` | Образование детей | Таҳсили фарзандон |
| `topic_family_withdrawn_child` | Общение с замкнутым ребёнком | Муошират бо фарзанди камгап ва дарунгаро |
| `topic_family_parents_dua` | Дуа родителей за детей | Дуои падару модар барои фарзандон |
| `topic_family_islamic_atmosphere` | Исламская атмосфера в доме | Муҳити исломӣ дар хона |
| `topic_family_joint_worship` | Совместное поклонение семьи | Ибодати муштараки оила |
| `topic_family_council` | Семейный совет | Машварати оилавӣ |
| `topic_family_hospitality` | Гостеприимство | Меҳмондорӣ |
| `topic_family_neighbors` | Отношение к соседям | Муносибат бо ҳамсоягон |
| `topic_family_budget` | Семейный бюджет | Буҷети оила |
| `topic_family_internal_debts` | Долги внутри семьи | Қарзҳо дар дохили оила |
| `topic_family_sick_relatives` | Забота о больных родственниках | Ғамхорӣ ба хешовандони бемор |
| `topic_life_halal_income` | Халяльный заработок | Даромади ҳалол |
| `topic_life_honest_trade` | Честность в торговле | Росткорӣ дар тиҷорат |
| `topic_life_work_worship` | Работа как поклонение | Кор ҳамчун ибодат |
| `topic_life_diligence` | Добросовестность в труде | Поквиҷдонӣ дар меҳнат |
| `topic_life_buyer_deception` | Обман покупателя | Фиреб додани харидор |
| `topic_life_hiding_defects` | Скрытие недостатков товара | Пинҳон кардани нуқсони мол |
| `topic_life_honest_measure` | Честная мера и вес | Андоза ва вазни одилона |
| `topic_life_bribery` | Взятка | Ришва |
| `topic_life_embezzlement` | Присвоение чужого имущества | Аз худ кардани моли дигарон |
| `topic_life_work_time` | Использование рабочего времени | Истифодаи вақти корӣ |
| `topic_life_employer_duty` | Ответственность работодателя | Масъулияти корфармо |
| `topic_life_worker_rights` | Права работника | Ҳуқуқи корманд |
| `topic_life_delayed_wages` | Задержка заработной платы | Ба таъхир андохтани музди меҳнат |
| `topic_life_business_partnership` | Партнёрство в бизнесе | Шарикӣ дар тиҷорат |
| `topic_life_trust_accountability` | Доверие и отчётность | Амонатдорӣ ва ҳисоботдиҳӣ |
| `topic_life_fair_competition` | Конкуренция без вреда | Рақобати бе зарар |
| `topic_life_keeping_promises` | Выполнение обещаний | Вафо ба ваъдаҳо |
| `topic_life_wealth_attitude` | Отношение к богатству | Муносибат ба сарват |
| `topic_life_debt_responsibility` | Долги и ответственность должника | Қарз ва масъулияти қарздор |
| `topic_life_dangerous_debt` | Когда долг становится опасным | Кай қарз хатарнок мешавад |
| `topic_life_repaying_debts` | Возвращение долгов | Баргардонидани қарз |
| `topic_life_wastefulness` | Расточительство | Исрофкорӣ |
| `topic_life_greed` | Жадность | Бахилӣ |
| `topic_life_household_budget` | Семейный бюджет | Буҷети оила |
| `topic_life_savings` | Накопления | Пасандоз |
| `topic_life_zakat_wealth` | Закят имущества | Закоти мол |
| `topic_life_sadaqah` | Садака | Садақа |
| `topic_life_inheritance` | Наследство | Мерос |
| `topic_life_others_property` | Чужое имущество | Моли дигарон |
| `topic_life_usury` | Ростовщичество | Рибохорӣ |
| `topic_life_time_value` | Ценность времени | Қадри вақт |
| `topic_life_daily_planning` | Планирование дня | Банақшагирии рӯз |
| `topic_life_procrastination` | Борьба с откладыванием дел | Мубориза бо ба таъхир гузоштани корҳо |
| `topic_life_balance` | Баланс семьи, работы и религии | Тавозуни оила, кор ва дин |
| `topic_life_discipline` | Дисциплина | Интизом |
| `topic_life_sleep_routine` | Сон и утренний распорядок | Хоб ва тартиби субҳгоҳӣ |
| `topic_life_early_morning` | Польза раннего начала дня | Фоидаи барвақт оғоз кардани рӯз |
| `topic_life_rest` | Отдых | Истироҳат |
| `topic_life_internet_time` | Интернет и потеря времени | Интернет ва талафи вақт |
| `topic_life_finishing_tasks` | Как доводить дела до конца | Чӣ гуна корро то анҷом расонем |
| `topic_life_neighbors_rights` | Права соседей | Ҳуқуқи ҳамсоягон |
| `topic_life_helping_needy` | Забота о нуждающихся | Ғамхорӣ ба ниёзмандон |
| `topic_life_public_responsibility` | Общественная ответственность | Масъулияти ҷамъиятӣ |
| `topic_life_law_compliance` | Соблюдение закона | Риояи қонун |
| `topic_life_environment` | Забота об окружающей среде | Ғамхорӣ ба муҳити зист |
| `topic_life_public_cleanliness` | Чистота общественных мест | Покизагии ҷойҳои ҷамъиятӣ |
| `topic_life_online_words` | Ответственность за слова в интернете | Масъулият барои сухан дар интернет |
| `topic_life_unverified_info` | Распространение непроверенной информации | Паҳн кардани маълумоти санҷиданашуда |
| `topic_life_disagreement_adab` | Исламский этикет разногласий | Одоби исломии ихтилоф |
| `topic_life_helping_hardship` | Помощь человеку в трудности | Кӯмак ба шахси дар мушкилӣ қарордошта |
| `topic_life_non_muslim_justice` | Справедливость к немусульманам | Адолат нисбат ба ғайримусулмонон |
| `topic_life_societal_benefit` | Полезность обществу | Судманд будан барои ҷомеа |
| `topic_life_hard_decisions` | Как принимать трудные решения | Чӣ гуна қарорҳои душвор қабул кунем |
| `topic_life_istikhara_advice` | Истихара и совет | Истихора ва машварат |
| `topic_life_success_failure` | Отношение к успеху и неудаче | Муносибат ба муваффақият ва нокомӣ |
| `topic_life_property_loss` | Потеря имущества | Аз даст додани молу мулк |
| `topic_life_unemployment` | Безработица | Бекорӣ |
| `topic_life_illness_treatment` | Болезнь и лечение | Беморӣ ва табобат |
| `topic_life_death_loved_one` | Смерть близкого | Вафоти шахси наздик |
| `topic_life_aging_preparation` | Подготовка к старости | Омодагӣ ба пиронсолӣ |

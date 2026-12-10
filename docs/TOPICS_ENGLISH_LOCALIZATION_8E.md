# English localization of the Topics catalog — Stage 8E

Date: 2026-07-14  
Status: **en catalog ready** (titles only, no content)

## Summary

| Metric | Value |
|--------|-------|
| en manifests | **231** |
| Sections | **6** |
| Language | **en** |
| sourceLocale | **ru** |
| Fallback to ru/tg/uz | **none** |

### Topics by section

| Section (en) | Key | Topics |
|--------------|-----|--------|
| Faith | `faith` | 25 |
| Worship | `worship` | 30 |
| Heart | `heart` | 32 |
| Character | `character` | 40 |
| Family | `family` | 44 |
| Life and Responsibility | `life_responsibility` | 60 |
| **Total** | | **231** |

## resourceId

All **231** `resourceId` values match ru, tg, and uz. Order is identical to `assets/content/ru/development_topics/index.json`.

## develop_patience (Patience)

| Aspect | Decision |
|--------|----------|
| resourceId | `develop_patience` |
| Catalog title en | **Patience** |
| `sabr.json` on en | **absent** |
| Behavior | `ContentUnavailableView` |
| RU | published material unchanged |

## Preparing screen (en)

- `topicPreparingLead` — “This material is currently being prepared.”
- `topicPreparingBody` — “It will be added to the application after editorial review, source verification, and religious review.”
- `topicPreparingStatusValue` — “In Preparation”
- `topicPreparingBackToList` — “Back to Topics”
- `topicPreparingAutoPublish` — empty (hidden in UI)

## Terminology

| Decision | Rationale |
|----------|-----------|
| **Faith** / **Iman** in titles | Canonical section name “Faith”; topic titles use “Iman” where specified |
| **Salah**, **Dua**, **Tawakkul** | Established Islamic terms in English UI |
| **Life and Responsibility** | `devAreaLife` in `app_en.arb` |
| **Modesty** vs **Modesty (Haya)** | Two distinct character topics as in ru catalog |

## Fallback

- `hasPublishedContent()` returns true only for `ru` + `develop_patience`
- No cross-locale body content for en/tg/uz

## Files

```
assets/content/en/development_topics/index.json
assets/content/en/development_topics/manifests/{id}.json
tools/generate_topics_8e_en.py
test/topics_english_localization_8e_test.dart
```

## Verification

```bash
py tools/generate_topics_8e_en.py
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-8e.apk`

## Results (2026-07-14)

| Check | Result |
|-------|--------|
| English manifests | **231** |
| Sections / topics | **6 / 231** |
| resourceId (ru/tg/uz/en) | identical, order preserved |
| `develop_patience` | catalog: **Patience**; content: **unavailable** (no RU fallback) |
| `flutter analyze` | 0 errors (1 info outside scope) |
| `flutter test` | **294** passed (excludes hanging `prayer_overview_debug_cleanup_7b_test.dart`) |
| `topics_english_localization_8e_test.dart` | **17** tests |
| APK | `release/test/taqwa-academy-debug-2026-07-14-8e.apk` |
| Cross-language fallback | none (`hasPublishedContent` only for `ru`) |

Illustrative UI mockups: `screenshots/8e_en_topics/` (Faith, Worship, Heart, Character, Family, Life and Responsibility).

## Full ID mapping (auto-generated)

| resourceId | RU | TG | UZ | EN |
|---|---|---|---|---|
| `topic_faith_what_is_iman` | Что такое иман | Имон чист? | Iymon nima? | What Is Iman? |
| `topic_faith_six_pillars` | Шесть столпов имана | Шаш рукни имон | Iymonning olti rukni | The Six Pillars of Iman |
| `topic_faith_belief_in_allah` | Вера в Аллаха | Имон ба Аллоҳ | Allohga iymon | Belief in Allah |
| `topic_faith_tawhid_meaning` | Единобожие и его значение | Тавҳид ва аҳамияти он | Tavhid va uning ahamiyati | Tawhid and Its Significance |
| `topic_faith_beautiful_names` | Прекрасные имена и качества Аллаха | Номҳо ва сифатҳои зебои Аллоҳ | Allohning go‘zal ismlari va sifatlari | The Beautiful Names and Attributes of Allah |
| `topic_faith_angels` | Вера в ангелов | Имон ба фариштагон | Farishtalarga iymon | Belief in the Angels |
| `topic_faith_books` | Вера в Писания Аллаха | Имон ба китобҳои Аллоҳ | Allohning kitoblariga iymon | Belief in the Books of Allah |
| `topic_faith_prophets` | Вера в пророков и посланников | Имон ба паёмбарон ва расулон | Payg‘ambarlar va rasullarga iymon | Belief in the Prophets and Messengers |
| `topic_faith_last_day` | Вера в Последний день | Имон ба рӯзи қиёмат | Oxirat kuniga iymon | Belief in the Last Day |
| `topic_faith_qadar` | Вера в предопределение | Имон ба тақдир | Taqdirga iymon | Belief in Divine Decree |
| `topic_faith_strengthening` | Как укреплять иман | Чӣ гуна имонро мустаҳкам кунем | Iymonni qanday mustahkamlash mumkin | How to Strengthen Iman |
| `topic_faith_strength_weakness` | Почему иман усиливается и ослабевает | Чаро имон зиёд ва кам мешавад | Nima uchun iymon kuchayadi va zaiflashadi | Why Iman Increases and Decreases |
| `topic_faith_live_heart_signs` | Признаки живого сердца и крепкой веры | Нишонаҳои дили зинда ва имони устувор | Tirik qalb va mustahkam iymon belgilari | Signs of a Living Heart and Strong Faith |
| `topic_faith_quran_strengthens` | Как Коран укрепляет веру | Қуръон чӣ гуна имонро мустаҳкам мекунад | Qur‘on iymonni qanday mustahkamlaydi | How the Qur'an Strengthens Faith |
| `topic_faith_signs_contemplation` | Размышление над знамениями Аллаха | Тафаккур дар нишонаҳои Аллоҳ | Allohning oyat va alomatlari haqida tafakkur qilish | Reflecting on the Signs of Allah |
| `topic_faith_in_trials` | Вера во время испытаний | Имон дар вақти озмоишҳо | Sinovlar vaqtida iymon | Faith During Trials |
| `topic_faith_dua` | Дуа как проявление веры | Дуо ҳамчун зуҳури имон | Duo iymonning namoyoni sifatida | Dua as a Manifestation of Faith |
| `topic_faith_tawakkul_causes` | Таваккул и принятие причин | Таваккул ва ба кор гирифтани сабабҳо | Tavakkul va sabablarni qo‘llash | Tawakkul and Taking the Means |
| `topic_faith_shirk` | Ширк: что это и почему он опасен | Ширк чист ва чаро хатарнок аст | Shirk nima va u nega xavfli? | Shirk: What It Is and Why It Is Dangerous |
| `topic_faith_superstitions` | Суеверия и ложные приметы | Хурофот ва фолҳои ботил | Xurofot va botil irimlar | Superstitions and False Omens |
| `topic_faith_fortune_telling` | Гадание, колдовство и обращение к предсказателям | Фолбинӣ, сеҳру ҷоду ва муроҷиат ба фолбинон | Folbinlik, sehr-jodu va folbinlarga murojaat qilish | Fortune-Telling, Magic, and Consulting Soothsayers |
| `topic_faith_religious_doubts` | Как относиться к религиозным сомнениям | Муносибат бо шубҳаҳои динӣ | Diniy shubhalarga qanday munosabatda bo‘lish kerak | How to Deal with Religious Doubts |
| `topic_faith_intrusive_thoughts` | Навязчивые мысли в вопросах веры | Васвасаҳо дар масъалаҳои имон | Iymon masalalaridagi vasvasalar | Intrusive Thoughts About Faith |
| `topic_faith_speaking_without_knowledge` | Опасность говорить о религии без знания | Хатари бе дониш сухан гуфтан дар бораи дин | Diniy bilimga ega bo‘lmasdan din haqida gapirish xavfi | The Danger of Speaking About Religion Without Knowledge |
| `topic_faith_love_fear_hope` | Любовь к Аллаху, страх и надежда | Муҳаббат ба Аллоҳ, тарс ва умед | Allohga muhabbat, qo‘rquv va umid | Love of Allah, Fear, and Hope |
| `topic_worship_what_is_ibadah` | Что такое поклонение | Ибодат чист? | Ibodat nima? | What Is Worship? |
| `topic_worship_sincerity` | Искренность в поклонении | Ихлос дар ибодат | Ibodatdagi ixlos | Sincerity in Worship |
| `topic_worship_following_sunnah` | Следование Сунне в поклонении | Пайравӣ аз Суннат дар ибодат | Ibodatda Sunnatga ergashish | Following the Sunnah in Worship |
| `topic_worship_intention` | Намерение и его значение | Ният ва аҳамияти он | Niyat va uning ahamiyati | Intention and Its Importance |
| `topic_worship_small_deeds` | Постоянство в малых благих делах | Давомнокӣ дар амалҳои неки хурд | Kichik yaxshi amallarda davomiylik | Consistency in Small Good Deeds |
| `topic_worship_obligatory_optional` | Баланс обязательного и дополнительного | Тавозун миёни амалҳои фарзӣ ва иловагӣ | Farz va qo‘shimcha amallar o‘rtasidagi muvozanat | Balancing Obligatory and Voluntary Acts |
| `topic_worship_transforms` | Почему поклонение меняет человека | Чаро ибодат инсонро тағйир медиҳад | Nima uchun ibodat insonni o‘zgartiradi | Why Worship Changes a Person |
| `topic_worship_acceptance_reasons` | Причины принятия благих дел | Сабабҳои қабули амалҳои нек | Yaxshi amallarning qabul bo‘lish sabablari | Reasons Why Good Deeds Are Accepted |
| `topic_worship_reduced_reward` | Что уменьшает награду за поклонение | Чӣ чиз савоби ибодатро кам мекунад | Ibodat savobini nima kamaytiradi | What Reduces the Reward of Worship |
| `topic_worship_spiritual_laziness` | Как бороться с духовной ленью | Чӣ гуна бо танбалии рӯҳонӣ мубориза барем | Ruhiy sustkashlik bilan qanday kurashish kerak | Overcoming Spiritual Laziness |
| `topic_worship_salah_importance` | Значение намаза в жизни мусульманина | Аҳамияти намоз дар зиндагии мусулмон | Namozning musulmon hayotidagi ahamiyati | The Importance of Salah in a Muslim's Life |
| `topic_worship_salah_preparation` | Подготовка к намазу | Омодагӣ ба намоз | Namozga tayyorgarlik | Preparing for Salah |
| `topic_worship_five_daily` | Сохранение пяти ежедневных намазов | Мунтазам адо кардани панҷ намози ҳаррӯза | Besh vaqt namozni muntazam ado etish | Preserving the Five Daily Prayers |
| `topic_worship_salah_on_time` | Намаз вовремя | Намозро дар вақташ адо кардан | Namozni o‘z vaqtida ado etish | Performing Salah on Time |
| `topic_worship_khushu` | Хушуъ в намазе | Хушӯъ дар намоз | Namozda xushu‘ | Khushu' in Salah |
| `topic_worship_mosque` | Намаз в мечети | Намоз дар масҷид | Masjidda namoz o‘qish | Salah in the Mosque |
| `topic_worship_jumuah` | Пятничный намаз | Намози ҷумъа | Juma namozi | Jumu'ah Prayer |
| `topic_worship_witr_night` | Витр и ночные молитвы | Витр ва намозҳои шабона | Vitr va tungi namozlar | Witr and Night Prayers |
| `topic_worship_missed_prayers` | Как восполнять пропущенные намазы | Чӣ гуна намозҳои қазошударо адо кунем | Qazo namozlarini qanday ado etish kerak | Making Up Missed Prayers |
| `topic_worship_salah_mistakes` | Частые ошибки в отношении намаза | Хатоҳои маъмул дар муносибат ба намоз | Namozga munosabatdagi keng tarqalgan xatolar | Common Mistakes Regarding Salah |
| `topic_worship_fasting` | Пост и его духовный смысл | Рӯза ва маънои рӯҳонии он | Ro‘za va uning ruhiy ma‘nosi | Fasting and Its Spiritual Meaning |
| `topic_worship_zakat` | Закят и очищение имущества | Закот ва поксозии мол | Zakot va molni poklash | Zakat and Purification of Wealth |
| `topic_worship_sadaqah` | Садака и скрытая благотворительность | Садақа ва хайрияи пинҳонӣ | Sadaqa va yashirin xayriya | Sadaqah and Hidden Charity |
| `topic_worship_quran_reading` | Чтение Корана как поклонение | Хондани Қуръон ҳамчун ибодат | Qur‘on o‘qish ibodat sifatida | Reciting the Qur'an as Worship |
| `topic_worship_dhikr` | Зикр Аллаха в течение дня | Зикри Аллоҳ дар давоми рӯз | Kun davomida Allohni zikr qilish | Remembering Allah Throughout the Day |
| `topic_worship_dua` | Дуа: смысл, условия и причины принятия | Дуо: маъно, шартҳо ва сабабҳои қабул | Duo: ma‘nosi, shartlari va qabul bo‘lish sabablari | Dua: Meaning, Conditions, and Reasons for Acceptance |
| `topic_worship_tawbah` | Покаяние как поклонение | Тавба ҳамчун ибодат | Tavba ibodat sifatida | Repentance as Worship |
| `topic_worship_hajj` | Хадж и его основные смыслы | Ҳаҷ ва маъноҳои асосии он | Haj va uning asosiy ma‘nolari | Hajj and Its Main Meanings |
| `topic_worship_udhiyah` | Курбан и смысл жертвоприношения | Қурбонӣ ва маънои забҳи қурбонӣ | Qurbonlik va jonliq so‘yishning ma‘nosi | Qurban and the Meaning of Sacrifice |
| `topic_worship_istikhara` | Истихара: когда и как её совершать | Истихора: кай ва чӣ гуна анҷом дода мешавад | Istixora: qachon va qanday ado etiladi | Istikharah: When and How to Perform It |
| `topic_heart_purification_need` | Почему необходимо очищать сердце | Чаро поксозии дил зарур аст | Nima uchun qalbni poklash zarur | Why the Heart Must Be Purified |
| `topic_heart_tawbah` | Тавба: возвращение к Аллаху | Тавба: бозгашт ба сӯи Аллоҳ | Tavba: Allohga qaytish | Tawbah: Returning to Allah |
| `topic_heart_ikhlas` | Ихлас: искренность перед Аллахом | Ихлос: самимият дар назди Аллоҳ | Ixlos: Alloh oldidagi samimiyat | Ikhlas: Sincerity Before Allah |
| `topic_heart_muhasaba` | Мухасаба | Муҳосаба: ҳисобрасии нафс | Muhosaba: o‘zini hisob-kitob qilish | Muhasabah |
| `topic_heart_muraqaba` | Муракаба | Муроқаба: эҳсоси назорати Аллоҳ | Muroqaba: Allohning nazoratini his qilish | Muraqabah |
| `topic_heart_love_allah` | Любовь к Аллаху | Муҳаббат ба Аллоҳ | Allohga muhabbat | Love of Allah |
| `topic_heart_fear_hope` | Страх перед Аллахом и надежда на Него | Тарс аз Аллоҳ ва умед ба Ӯ | Allohdan qo‘rqish va Undan umid qilish | Fear of Allah and Hope in Him |
| `topic_heart_haya` | Стыдливость перед Аллахом | Ҳаё дар назди Аллоҳ | Alloh oldidagi hayo | Modesty Before Allah |
| `topic_heart_ridha` | Удовлетворённость предопределением | Ризоят ба тақдир | Taqdirga rozi bo‘lish | Contentment with Divine Decree |
| `topic_heart_tawakkul` | Таваккул | Таваккул | Tavakkul | Tawakkul |
| `topic_heart_shukr` | Шукр | Шукр | Shukr | Shukr |
| `topic_heart_zuhd` | Зухд | Зуҳд | Zuhd | Zuhd |
| `topic_heart_riya` | Рия | Риё | Riyo | Riya |
| `topic_heart_self_admiration` | Самодовольство | Худписандӣ | O‘z amallaridan mag‘rurlanish | Self-Admiration |
| `topic_heart_arrogance` | Высокомерие | Такаббур | Kibr | Arrogance |
| `topic_heart_envy` | Зависть | Ҳасад | Hasad | Envy |
| `topic_heart_malice` | Злоба и желание мести | Кина ва хоҳиши интиқом | Gina va qasos olish istagi | Hatred and the Desire for Revenge |
| `topic_heart_worldly_love` | Любовь к мирскому | Дилбастагӣ ба дунё | Dunyoga haddan tashqari bog‘lanish | Attachment to the World |
| `topic_heart_greed` | Жадность | Бахилӣ | Ochko‘zlik | Greed |
| `topic_heart_praise_love` | Любовь к похвале | Дӯст доштани ситоиш | Maqtovni yaxshi ko‘rish | Love of Praise |
| `topic_heart_bad_opinion_allah` | Плохое мнение об Аллахе | Гумони бад ба Аллоҳ | Alloh haqida yomon gumonda bo‘lish | Having Bad Thoughts About Allah |
| `topic_heart_despair` | Отчаяние | Ноумедӣ | Umidsizlik | Despair |
| `topic_heart_heedlessness` | Беспечность сердца | Ғафлати дил | Qalb g‘aflati | Heedlessness of the Heart |
| `topic_heart_hardness` | Жестокость сердца | Сахтии дил | Qalb qattiqligi | Hardness of the Heart |
| `topic_heart_emptiness` | Духовная пустота | Холигии рӯҳонӣ | Ruhiy bo‘shliq | Spiritual Emptiness |
| `topic_heart_revival` | Как оживить сердце | Чӣ гуна дилро зинда кунем | Qalbni qanday tiriltirish mumkin | How to Revive the Heart |
| `topic_heart_sin_impact` | Влияние грехов на сердце | Таъсири гуноҳҳо ба дил | Gunohlarning qalbga ta‘siri | The Effect of Sins on the Heart |
| `topic_heart_quran_impact` | Влияние Корана на сердце | Таъсири Қуръон ба дил | Qur‘onning qalbga ta‘siri | The Effect of the Qur'an on the Heart |
| `topic_heart_contemplation` | Польза размышления | Фоидаи тафаккур | Tafakkurning foydasi | The Benefits of Reflection |
| `topic_heart_anxiety_faith` | Как переживать тревогу с верой | Чӣ гуна изтиробро бо имон паси сар кунем | Tashvishni iymon bilan qanday yengish mumkin | Facing Anxiety with Faith |
| `topic_heart_return_after_fall` | Как вернуться к Аллаху после падения | Чӣ гуна пас аз лағзиш ба сӯи Аллоҳ баргардем | Xatodan keyin Allohga qanday qaytish mumkin | Returning to Allah After Falling into Sin |
| `topic_heart_sincere_repentance` | Признаки искреннего покаяния | Нишонаҳои тавбаи самимӣ | Samimiy tavbaning belgilari | Signs of Sincere Repentance |
| `develop_patience` | Сабр | Сабр | Sabr | Patience |
| `topic_character_sidq` | Правдивость | Ростгӯӣ | Rostgo‘ylik | Truthfulness |
| `topic_character_hilm` | Мягкость | Нармӣ | Muloyimlik | Gentleness |
| `topic_character_haya` | Скромность | Хоксорӣ | Kamtarlik | Modesty |
| `topic_character_tawadu` | Смирение | Фурӯтанӣ | Tavoze‘ | Humility |
| `topic_character_rahma` | Милосердие | Раҳмдилӣ | Rahmdillik | Mercy |
| `topic_character_adl` | Справедливость | Адолат | Adolat | Justice |
| `topic_character_keeping_promise` | Верность обещанию | Вафо ба ваъда | Va‘daga vafo | Keeping Promises |
| `topic_character_reliability` | Надёжность | Амонатдорӣ | Ishonchlilik | Trustworthiness |
| `topic_character_generosity` | Щедрость | Саховатмандӣ | Saxiylik | Generosity |
| `topic_character_courage` | Мужество | Шуҷоат | Shijoat | Courage |
| `topic_character_chastity` | Целомудрие | Покдоманӣ | Iffat | Chastity |
| `topic_character_modesty` | Стыдливость | Ҳаё | Hayo | Modesty (Haya) |
| `topic_character_forgiveness` | Прощение | Бахшиш | Kechirimlilik | Forgiveness |
| `topic_character_gratitude_people` | Благодарность людям | Сипосгузорӣ ба одамон | Odamlarga minnatdorlik | Gratitude to People |
| `topic_character_anger_management` | Управление гневом | Идора кардани хашм | G‘azabni boshqarish | Controlling Anger |
| `topic_character_rudeness` | Грубость | Дуруштӣ | Qo‘pollik | Harshness |
| `topic_character_lying` | Ложь | Дурӯғ | Yolg‘on | Lying |
| `topic_character_gossip` | Сплетни | Ғайбат | G‘iybat | Backbiting |
| `topic_character_slander` | Клевета | Тӯҳмат | Tuhmat | Slander |
| `topic_character_mockery` | Насмешки | Масхара кардани дигарон | Boshqalarni masxara qilish | Mockery |
| `topic_character_schadenfreude` | Злорадство | Шодӣ аз мусибати дигарон | Birovning musibatidan quvonish | Rejoicing at Others' Misfortune |
| `topic_character_suspicion` | Подозрительность | Бадгумонӣ | Badgumonlik | Suspicion |
| `topic_character_resentment` | Обидчивость | Зудранҷӣ | Tez ranjish | Being Easily Offended |
| `topic_character_stubbornness` | Упрямство | Якравӣ | O‘jarlik | Stubbornness |
| `topic_character_haste` | Поспешность | Шитобкорӣ | Shoshqaloqlik | Hastiness |
| `topic_character_idle_talk` | Пустословие | Беҳудагӯӣ | Behuda gapirish | Idle Talk |
| `topic_character_hypocrisy` | Двуличие | Дурӯягӣ | Ikkiyuzlamachilik | Hypocrisy |
| `topic_character_injustice` | Несправедливость | Беадолатӣ | Adolatsizlik | Injustice |
| `topic_character_ingratitude` | Неблагодарность | Ношукрӣ | Noshukrlik | Ingratitude |
| `topic_character_speech_adab` | Адаб разговора | Одоби сухан гуфтан | Suhbat odobi | Etiquette of Speech |
| `topic_character_listening` | Умение слушать | Маҳорати гӯш кардан | Tinglashni bilish | Learning to Listen |
| `topic_character_giving_advice` | Как давать совет | Чӣ гуна насиҳат кунем | Qanday nasihat qilish kerak | How to Give Advice |
| `topic_character_accepting_criticism` | Как принимать критику | Чӣ гуна танқидро қабул кунем | Tanqidni qanday qabul qilish kerak | How to Accept Criticism |
| `topic_character_admitting_mistakes` | Как признавать ошибки | Чӣ гуна хатои худро эътироф кунем | O‘z xatosini qanday tan olish kerak | How to Admit Mistakes |
| `topic_character_conflict` | Поведение при конфликте | Рафтор дар вақти муноқиша | Nizo paytidagi xulq | Conduct During Conflict |
| `topic_character_respect_elders` | Уважение к старшим | Эҳтироми калонсолон | Kattalarga hurmat | Respect for Elders |
| `topic_character_husnuz_zan` | Хорошее мнение о людях | Гумони нек ба одамон | Odamlar haqida yaxshi gumonda bo‘lish | Thinking Well of Others |
| `topic_character_others_rights` | Соблюдение чужих прав | Риояи ҳуқуқи дигарон | Boshqalarning huquqlariga rioya qilish | Respecting the Rights of Others |
| `topic_character_online` | Исламский характер в интернете | Ахлоқи исломӣ дар интернет | Internetdagi islomiy axloq | Islamic Character on the Internet |
| `topic_family_honoring_parents` | Почтение к родителям | Некӣ ва эҳтиром ба падару модар | Ota-onaga yaxshilik va hurmat | Honoring Parents |
| `topic_family_children_duties` | Обязанности детей перед родителями | Вазифаҳои фарзандон дар назди падару модар | Farzandlarning ota-ona oldidagi vazifalari | Children's Duties Toward Their Parents |
| `topic_family_elderly_care` | Забота о пожилых родителях | Ғамхорӣ ба падару модари солхӯрда | Keksa ota-onaga g‘amxo‘rlik | Caring for Elderly Parents |
| `topic_family_kinship` | Родственные связи | Пайвандҳои хешовандӣ | Qarindoshlik aloqalari | Maintaining Family Ties |
| `topic_family_restoring_ties` | Как восстановить отношения | Чӣ гуна муносибатҳои вайроншударо барқарор кунем | Buzilgan munosabatlarni qanday tiklash mumkin | Restoring Broken Relationships |
| `topic_family_obedience_limits` | Границы послушания родителям | Ҳудуди итоат ба падару модар | Ota-onaga itoat qilish chegaralari | The Limits of Obedience to Parents |
| `topic_family_non_muslim_relatives` | Отношение к неверующим родственникам | Муносибат бо хешовандони ғайримусулмон | Musulmon bo‘lmagan qarindoshlarga munosabat | Relations with Non-Muslim Relatives |
| `topic_family_property_disputes` | Семейные имущественные споры | Баҳсҳои оилавӣ бар сари молу мулк | Oiladagi mulkiy nizolar | Family Property Disputes |
| `topic_family_marriage_goals` | Цели брака | Ҳадафҳои издивоҷ | Nikohning maqsadlari | The Purpose of Marriage |
| `topic_family_spouse_choice` | Выбор супруга | Интихоби ҳамсар | Turmush o‘rtog‘ini tanlash | Choosing a Spouse |
| `topic_family_marriage_prep` | Подготовка к браку | Омодагӣ ба издивоҷ | Nikohga tayyorgarlik | Preparing for Marriage |
| `topic_family_spouse_rights` | Права мужа и жены | Ҳуқуқи зану шавҳар | Er va xotinning huquqlari | The Rights of Husband and Wife |
| `topic_family_mutual_respect` | Взаимное уважение | Эҳтироми мутақобила | O‘zaro hurmat | Mutual Respect |
| `topic_family_love_mercy` | Любовь и милосердие | Муҳаббат ва раҳмдилӣ | Muhabbat va rahm-shafqat | Love and Mercy |
| `topic_family_provision` | Материальное обеспечение семьи | Таъмини моддии оила | Oilani moddiy ta‘minlash | Financial Support of the Family |
| `topic_family_household_duties` | Домашние обязанности | Вазифаҳои хонаводагӣ | Uydagi vazifalar | Household Responsibilities |
| `topic_family_jealousy` | Ревность | Рашк | Rashk | Jealousy |
| `topic_family_secrets` | Тайны семьи | Сирри оила | Oila sirlari | Family Secrets |
| `topic_family_conflicts` | Семейные конфликты | Муноқишаҳои оилавӣ | Oilaviy nizolar | Family Conflicts |
| `topic_family_spousal_forgiveness` | Прощение между супругами | Бахшиши ҳамдигар миёни ҳамсарон | Er-xotin o‘rtasidagi kechirimlilik | Forgiveness Between Spouses |
| `topic_family_relatives_interference` | Вмешательство родственников | Дахолати хешовандон ба зиндагии оилавӣ | Qarindoshlarning oilaviy hayotga aralashuvi | Interference of Relatives |
| `topic_family_divorce` | Развод | Талоқ | Taloq | Divorce |
| `topic_family_post_divorce_rights` | Права после развода | Ҳуқуқҳо пас аз талоқ | Taloqdan keyingi huquqlar | Rights After Divorce |
| `topic_family_children_amanah` | Дети как аманат | Фарзандон ҳамчун амонат | Farzandlar omonat sifatida | Children as a Trust |
| `topic_family_parent_responsibility` | Ответственность родителей | Масъулияти падару модар | Ota-onaning mas‘uliyati | Parents' Responsibilities |
| `topic_family_children_faith` | Воспитание веры у детей | Тарбияи имон дар фарзандон | Farzandlarda iymonni tarbiyalash | Nurturing Faith in Children |
| `topic_family_teaching_salah` | Обучение ребёнка намазу | Омӯзонидани намоз ба фарзанд | Bolaga namozni o‘rgatish | Teaching Children Salah |
| `topic_family_discipline` | Мягкость и дисциплина | Нармӣ ва интизом | Muloyimlik va intizom | Gentleness and Discipline |
| `topic_family_child_humiliation` | Унижение ребёнка | Таҳқири фарзанд | Bolani kamsitish | Humiliating a Child |
| `topic_family_fairness_children` | Справедливость между детьми | Адолат миёни фарзандон | Farzandlar o‘rtasida adolat | Fairness Among Children |
| `topic_family_parent_example` | Личный пример родителей | Намунаи шахсии падару модар | Ota-onaning shaxsiy namunasi | Parents as Role Models |
| `topic_family_adolescence` | Подростковый возраст | Давраи наврасӣ | O‘smirlik davri | Adolescence |
| `topic_family_children_internet` | Интернет и дети | Интернет ва фарзандон | Internet va bolalar | The Internet and Children |
| `topic_family_children_education` | Образование детей | Таҳсили фарзандон | Farzandlarning ta‘limi | Children's Education |
| `topic_family_withdrawn_child` | Общение с замкнутым ребёнком | Муошират бо фарзанди камгап ва дарунгаро | Tortinchoq va o‘ziga yopiq bola bilan muloqot | Communicating with a Reserved Child |
| `topic_family_parents_dua` | Дуа родителей за детей | Дуои падару модар барои фарзандон | Ota-onaning farzandlar uchun duosi | Parents' Dua for Their Children |
| `topic_family_islamic_atmosphere` | Исламская атмосфера в доме | Муҳити исломӣ дар хона | Uydagi islomiy muhit | An Islamic Atmosphere at Home |
| `topic_family_joint_worship` | Совместное поклонение семьи | Ибодати муштараки оила | Oilaning birgalikdagi ibodati | Family Worship |
| `topic_family_council` | Семейный совет | Машварати оилавӣ | Oilaviy maslahat | Family Consultation |
| `topic_family_hospitality` | Гостеприимство | Меҳмондорӣ | Mehmondo‘stlik | Hospitality |
| `topic_family_neighbors` | Отношение к соседям | Муносибат бо ҳамсоягон | Qo‘shnilarga munosabat | Relations with Neighbors |
| `topic_family_budget` | Семейный бюджет | Буҷети оила | Oila byudjeti | Family Budget |
| `topic_family_internal_debts` | Долги внутри семьи | Қарзҳо дар дохили оила | Oila ichidagi qarzlar | Debts Within the Family |
| `topic_family_sick_relatives` | Забота о больных родственниках | Ғамхорӣ ба хешовандони бемор | Bemor qarindoshlarga g‘amxo‘rlik | Caring for Sick Relatives |
| `topic_life_halal_income` | Халяльный заработок | Даромади ҳалол | Halol daromad | Halal Earnings |
| `topic_life_honest_trade` | Честность в торговле | Росткорӣ дар тиҷорат | Savdoda halollik | Honesty in Trade |
| `topic_life_work_worship` | Работа как поклонение | Кор ҳамчун ибодат | Mehnat ibodat sifatida | Work as Worship |
| `topic_life_diligence` | Добросовестность в труде | Поквиҷдонӣ дар меҳнат | Mehnatda vijdonlilik | Diligence at Work |
| `topic_life_buyer_deception` | Обман покупателя | Фиреб додани харидор | Xaridorni aldash | Deceiving Customers |
| `topic_life_hiding_defects` | Скрытие недостатков товара | Пинҳон кардани нуқсони мол | Tovarning nuqsonini yashirish | Concealing Product Defects |
| `topic_life_honest_measure` | Честная мера и вес | Андоза ва вазни одилона | Adolatli o‘lchov va tarozi | Honest Weights and Measures |
| `topic_life_bribery` | Взятка | Ришва | Pora | Bribery |
| `topic_life_embezzlement` | Присвоение чужого имущества | Аз худ кардани моли дигарон | O‘zganing molini o‘zlashtirish | Misappropriating Others' Property |
| `topic_life_work_time` | Использование рабочего времени | Истифодаи вақти корӣ | Ish vaqtidan foydalanish | Using Working Time Responsibly |
| `topic_life_employer_duty` | Ответственность работодателя | Масъулияти корфармо | Ish beruvchining mas‘uliyati | Employer's Responsibility |
| `topic_life_worker_rights` | Права работника | Ҳуқуқи корманд | Xodimning huquqlari | Employee Rights |
| `topic_life_delayed_wages` | Задержка заработной платы | Ба таъхир андохтани музди меҳнат | Ish haqini kechiktirish | Delaying Wages |
| `topic_life_business_partnership` | Партнёрство в бизнесе | Шарикӣ дар тиҷорат | Biznesdagi sheriklik | Business Partnerships |
| `topic_life_trust_accountability` | Доверие и отчётность | Амонатдорӣ ва ҳисоботдиҳӣ | Ishonch va hisobdorlik | Trust and Accountability |
| `topic_life_fair_competition` | Конкуренция без вреда | Рақобати бе зарар | Zarar yetkazmaydigan raqobat | Fair Competition |
| `topic_life_keeping_promises` | Выполнение обещаний | Вафо ба ваъдаҳо | Va‘dalarni bajarish | Fulfilling Promises |
| `topic_life_wealth_attitude` | Отношение к богатству | Муносибат ба сарват | Boylikka munosabat | Attitude Toward Wealth |
| `topic_life_debt_responsibility` | Долги и ответственность должника | Қарз ва масъулияти қарздор | Qarz va qarzdorning mas‘uliyati | Debt and the Debtor's Responsibility |
| `topic_life_dangerous_debt` | Когда долг становится опасным | Кай қарз хатарнок мешавад | Qachon qarz xavfli bo‘lib qoladi | When Debt Becomes Dangerous |
| `topic_life_repaying_debts` | Возвращение долгов | Баргардонидани қарз | Qarzlarni qaytarish | Repaying Debts |
| `topic_life_wastefulness` | Расточительство | Исрофкорӣ | Isrofgarchilik | Wastefulness |
| `topic_life_greed` | Жадность | Бахилӣ | Baxillik | Stinginess |
| `topic_life_household_budget` | Семейный бюджет | Буҷети оила | Oila byudjeti | Family Budget |
| `topic_life_savings` | Накопления | Пасандоз | Jamg‘arma | Savings |
| `topic_life_zakat_wealth` | Закят имущества | Закоти мол | Mol zakoti | Zakat on Wealth |
| `topic_life_sadaqah` | Садака | Садақа | Sadaqa | Sadaqah |
| `topic_life_inheritance` | Наследство | Мерос | Meros | Inheritance |
| `topic_life_others_property` | Чужое имущество | Моли дигарон | O‘zganing mol-mulki | Other People's Property |
| `topic_life_usury` | Ростовщичество | Рибохорӣ | Ribo va sudxo‘rlik | Usury (Riba) |
| `topic_life_time_value` | Ценность времени | Қадри вақт | Vaqtning qadri | The Value of Time |
| `topic_life_daily_planning` | Планирование дня | Банақшагирии рӯз | Kunni rejalashtirish | Planning the Day |
| `topic_life_procrastination` | Борьба с откладыванием дел | Мубориза бо ба таъхир гузоштани корҳо | Ishlarni ortga surishga qarshi kurash | Overcoming Procrastination |
| `topic_life_balance` | Баланс семьи, работы и религии | Тавозуни оила, кор ва дин | Oila, ish va din o‘rtasidagi muvozanat | Balancing Family, Work, and Religion |
| `topic_life_discipline` | Дисциплина | Интизом | Intizom | Discipline |
| `topic_life_sleep_routine` | Сон и утренний распорядок | Хоб ва тартиби субҳгоҳӣ | Uyqu va tonggi tartib | Sleep and Morning Routine |
| `topic_life_early_morning` | Польза раннего начала дня | Фоидаи барвақт оғоз кардани рӯз | Kunni erta boshlashning foydasi | The Benefits of Starting the Day Early |
| `topic_life_rest` | Отдых | Истироҳат | Dam olish | Rest |
| `topic_life_internet_time` | Интернет и потеря времени | Интернет ва талафи вақт | Internet va vaqtni yo‘qotish | The Internet and Wasting Time |
| `topic_life_finishing_tasks` | Как доводить дела до конца | Чӣ гуна корро то анҷом расонем | Ishni qanday oxirigacha yetkazish mumkin | Finishing What You Start |
| `topic_life_neighbors_rights` | Права соседей | Ҳуқуқи ҳамсоягон | Qo‘shnilarning huquqlari | Neighbors' Rights |
| `topic_life_helping_needy` | Забота о нуждающихся | Ғамхорӣ ба ниёзмандон | Muhtojlarga g‘amxo‘rlik | Caring for Those in Need |
| `topic_life_public_responsibility` | Общественная ответственность | Масъулияти ҷамъиятӣ | Jamiyat oldidagi mas‘uliyat | Social Responsibility |
| `topic_life_law_compliance` | Соблюдение закона | Риояи қонун | Qonunga rioya qilish | Obeying the Law |
| `topic_life_environment` | Забота об окружающей среде | Ғамхорӣ ба муҳити зист | Atrof-muhitga g‘amxo‘rlik | Caring for the Environment |
| `topic_life_public_cleanliness` | Чистота общественных мест | Покизагии ҷойҳои ҷамъиятӣ | Jamoat joylarining tozaligi | Cleanliness of Public Places |
| `topic_life_online_words` | Ответственность за слова в интернете | Масъулият барои сухан дар интернет | Internetdagi so‘zlar uchun mas‘uliyat | Responsibility for Words on the Internet |
| `topic_life_unverified_info` | Распространение непроверенной информации | Паҳн кардани маълумоти санҷиданашуда | Tekshirilmagan ma‘lumotni tarqatish | Spreading Unverified Information |
| `topic_life_disagreement_adab` | Исламский этикет разногласий | Одоби исломии ихтилоф | Islomiy ixtilof odobi | Islamic Etiquette of Disagreement |
| `topic_life_helping_hardship` | Помощь человеку в трудности | Кӯмак ба шахси дар мушкилӣ қарордошта | Qiyinchilikdagi insonga yordam berish | Helping Someone in Difficulty |
| `topic_life_non_muslim_justice` | Справедливость к немусульманам | Адолат нисбат ба ғайримусулмонон | Musulmon bo‘lmaganlarga nisbatan adolat | Justice Toward Non-Muslims |
| `topic_life_societal_benefit` | Полезность обществу | Судманд будан барои ҷомеа | Jamiyatga foydali bo‘lish | Being Beneficial to Society |
| `topic_life_hard_decisions` | Как принимать трудные решения | Чӣ гуна қарорҳои душвор қабул кунем | Qiyin qarorlarni qanday qabul qilish kerak | Making Difficult Decisions |
| `topic_life_istikhara_advice` | Истихара и совет | Истихора ва машварат | Istixora va maslahat | Istikharah and Consultation |
| `topic_life_success_failure` | Отношение к успеху и неудаче | Муносибат ба муваффақият ва нокомӣ | Muvaffaqiyat va muvaffaqiyatsizlikka munosabat | Attitude Toward Success and Failure |
| `topic_life_property_loss` | Потеря имущества | Аз даст додани молу мулк | Mol-mulkni yo‘qotish | Loss of Property |
| `topic_life_unemployment` | Безработица | Бекорӣ | Ishsizlik | Unemployment |
| `topic_life_illness_treatment` | Болезнь и лечение | Беморӣ ва табобат | Kasallik va davolanish | Illness and Treatment |
| `topic_life_death_loved_one` | Смерть близкого | Вафоти шахси наздик | Yaqin insonning vafoti | The Death of a Loved One |
| `topic_life_aging_preparation` | Подготовка к старости | Омодагӣ ба пиронсолӣ | Keksalikka tayyorgarlik | Preparing for Old Age |

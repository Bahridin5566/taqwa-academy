import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region.dart';
import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region_status.dart';

/// Official regional offsets from Маркази Исломии Ҷумҳурии Тоҷикистон.
/// Source: https://www.shuroiulamo.tj/tj/namaz (footnote under monthly table)
class TajikistanRegionRegistry {
  TajikistanRegionRegistry._();

  static const sourceUrl = 'https://www.shuroiulamo.tj/tj/namaz';
  static final sourceCheckedAt = DateTime.utc(2026, 7, 14);

  static const dushanbeId = 'dushanbe';

  static final TajikistanRegion dushanbe = TajikistanRegion(
    id: dushanbeId,
    names: const TajikistanRegionNames(
      tg: 'Душанбе',
      ru: 'Душанбе',
      en: 'Dushanbe',
      uz: 'Dushanbe',
      aliases: ['Dushanbe', 'Душанбе', 'Duşanbe'],
    ),
    latitude: 38.5598,
    longitude: 68.7870,
    offsetMinutes: 0,
    sourceUrl: sourceUrl,
    sourceCheckedAt: sourceCheckedAt,
    status: TajikistanRegionStatus.official,
  );

  static final List<TajikistanRegion> regions = [
    dushanbe,
    // Earlier than Dushanbe
    _region(
      id: 'istaravshan',
      tg: 'Истаравшан',
      ru: 'Истаравшан',
      en: 'Istaravshan',
      uz: 'Istaravshon',
      lat: 39.9142,
      lng: 69.0283,
      offset: -1,
      aliases: ['Ура-Тюбе', 'Uroteppa'],
    ),
    _region(
      id: 'kulob',
      tg: 'Кӯлоб',
      ru: 'Куляб',
      en: 'Kulob',
      uz: 'Kulob',
      lat: 37.9146,
      lng: 69.7845,
      offset: -4,
    ),
    _region(
      id: 'khujand',
      tg: 'Хуҷанд',
      ru: 'Худжанд',
      en: 'Khujand',
      uz: 'Xo\'jand',
      lat: 40.2826,
      lng: 69.6222,
      offset: -3,
      aliases: ['Khojand', 'Ходжент', 'Худжанд', 'Xo\'jand'],
    ),
    _region(
      id: 'rasht',
      tg: 'Рашт',
      ru: 'Рашт',
      en: 'Rasht',
      uz: 'Rasht',
      lat: 39.0306,
      lng: 70.3744,
      offset: -6,
      aliases: ['Ғарм', 'Gharm'],
    ),
    _region(
      id: 'konibodom',
      tg: 'Конибодом',
      ru: 'Канибадам',
      en: 'Konibodom',
      uz: 'Konibodom',
      lat: 40.2953,
      lng: 70.4322,
      offset: -6,
      aliases: ['Kanibadam'],
    ),
    _region(
      id: 'isfara',
      tg: 'Исфара',
      ru: 'Исфара',
      en: 'Isfara',
      uz: 'Isfara',
      lat: 40.1265,
      lng: 70.6253,
      offset: -7,
      aliases: ['Исфара'],
    ),
    _region(
      id: 'asht',
      tg: 'Ашт',
      ru: 'Ашт',
      en: 'Asht',
      uz: 'Asht',
      lat: 40.6333,
      lng: 70.3667,
      offset: -6,
    ),
    _region(
      id: 'khorog',
      tg: 'Хоруғ',
      ru: 'Хорог',
      en: 'Khorog',
      uz: 'Xo\'rog',
      lat: 37.4917,
      lng: 71.5517,
      offset: -11,
      aliases: ['Khorugh', 'Хоруг'],
    ),
    _region(
      id: 'murghob',
      tg: 'Мурғоб',
      ru: 'Мургаб',
      en: 'Murghob',
      uz: 'Murg\'ob',
      lat: 38.1706,
      lng: 73.9667,
      offset: -20,
      aliases: ['Murgab'],
    ),
    _region(
      id: 'hamadoni',
      tg: 'Ҳамадонӣ',
      ru: 'Хамадони',
      en: 'Hamadoni',
      uz: 'Hamadoniy',
      lat: 37.4531,
      lng: 69.5103,
      offset: -3,
    ),
    _region(
      id: 'shamsiddin_shohin',
      tg: 'Шамсиддин Шоҳин',
      ru: 'Шамсиддин Шохин',
      en: 'Shamsiddin Shohin',
      uz: 'Shamsiddin Shohin',
      lat: 37.8586,
      lng: 69.6597,
      offset: -5,
    ),
    _region(
      id: 'muminobod',
      tg: 'Муминобод',
      ru: 'Муминабад',
      en: 'Muminobod',
      uz: 'Muminobod',
      lat: 38.1056,
      lng: 70.0397,
      offset: -5,
      aliases: ['Muminabad'],
    ),
    // Later than Dushanbe
    _region(
      id: 'bokhtar',
      tg: 'Бохтар',
      ru: 'Бохтар',
      en: 'Bokhtar',
      uz: 'Bo\'xtar',
      lat: 37.8364,
      lng: 68.7803,
      offset: 4,
      aliases: ['Қӯрғонтеппа', 'Курган-Тюбе', 'Qurghonteppa', 'Kurgan-Tyube'],
    ),
    _region(
      id: 'panjakent',
      tg: 'Панҷакент',
      ru: 'Пенджикент',
      en: 'Panjakent',
      uz: 'Panjakent',
      lat: 39.4953,
      lng: 67.6094,
      offset: 5,
      aliases: ['Penjikent'],
    ),
    _region(
      id: 'shahritus',
      tg: 'Шаҳритус',
      ru: 'Шахритус',
      en: 'Shahritus',
      uz: 'Shahritus',
      lat: 37.2658,
      lng: 68.1467,
      offset: 3,
      aliases: ['Шахристан', 'Shaartuz'],
    ),
    _region(
      id: 'nosiri_khusrav',
      tg: 'Носири Хусрав',
      ru: 'Носири Хусрав',
      en: 'Nosiri Khusrav',
      uz: 'Nosiri Xusrav',
      lat: 37.4350,
      lng: 70.2767,
      offset: 4,
      aliases: ['Н. Хусрав', 'N. Khusrav', 'Khosrov'],
    ),
    _region(
      id: 'tursunzoda',
      tg: 'Турсунзода',
      ru: 'Турсунзаде',
      en: 'Tursunzoda',
      uz: 'Tursunzoda',
      lat: 38.5128,
      lng: 68.2319,
      offset: 3,
      aliases: ['Tursunzade', 'Regar'],
    ),
    // Requires verification — NOT auto-selected
    TajikistanRegion(
      id: 'ayni',
      names: const TajikistanRegionNames(
        tg: 'Айнӣ',
        ru: 'Айни',
        en: 'Ayni',
        uz: 'Ayni',
        aliases: ['Aini', 'Айни'],
      ),
      latitude: 39.3942,
      longitude: 68.7842,
      offsetMinutes: 0,
      sourceUrl: sourceUrl,
      sourceCheckedAt: sourceCheckedAt,
      status: TajikistanRegionStatus.requiresSourceVerification,
    ),
  ];

  static List<TajikistanRegion> get selectableRegions =>
      regions.where((r) => r.isAutoSelectable).toList();

  static TajikistanRegion? byId(String? id) {
    if (id == null) return null;
    for (final region in regions) {
      if (region.id == id) return region;
    }
    return null;
  }

  static TajikistanRegion? byLabel(String label) {
    for (final region in regions) {
      if (region.names.matchesLabel(label)) return region;
    }
    return null;
  }

  static TajikistanRegion _region({
    required String id,
    required String tg,
    required String ru,
    required String en,
    required String uz,
    required double lat,
    required double lng,
    required int offset,
    List<String> aliases = const [],
  }) {
    return TajikistanRegion(
      id: id,
      names: TajikistanRegionNames(
        tg: tg,
        ru: ru,
        en: en,
        uz: uz,
        aliases: aliases,
      ),
      latitude: lat,
      longitude: lng,
      offsetMinutes: offset,
      sourceUrl: sourceUrl,
      sourceCheckedAt: sourceCheckedAt,
      status: TajikistanRegionStatus.official,
    );
  }
}

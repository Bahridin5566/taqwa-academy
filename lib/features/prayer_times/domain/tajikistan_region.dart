import 'package:taqwa_academy/features/prayer_times/domain/tajikistan_region_status.dart';

class TajikistanRegion {
  const TajikistanRegion({
    required this.id,
    required this.names,
    required this.latitude,
    required this.longitude,
    required this.offsetMinutes,
    required this.sourceUrl,
    required this.sourceCheckedAt,
    required this.status,
  });

  final String id;
  final TajikistanRegionNames names;
  final double latitude;
  final double longitude;

  /// Minutes relative to Dushanbe official schedule (negative = earlier).
  final int offsetMinutes;
  final String sourceUrl;
  final DateTime sourceCheckedAt;
  final TajikistanRegionStatus status;

  bool get isAutoSelectable => status == TajikistanRegionStatus.official;
}

class TajikistanRegionNames {
  const TajikistanRegionNames({
    required this.tg,
    required this.ru,
    required this.en,
    required this.uz,
    this.aliases = const [],
  });

  final String tg;
  final String ru;
  final String en;
  final String uz;
  final List<String> aliases;

  String forLocale(String languageCode) {
    return switch (languageCode) {
      'tg' => tg,
      'ru' => ru,
      'uz' => uz,
      _ => en,
    };
  }

  bool matchesLabel(String label) {
    final normalized = _normalize(label);
    if (normalized.isEmpty) return false;
    for (final candidate in [tg, ru, en, uz, ...aliases]) {
      if (_normalize(candidate) == normalized) return true;
    }
    return false;
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll('ё', 'е');
}

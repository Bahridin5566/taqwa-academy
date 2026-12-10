import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_month_calendar.dart';

class OfficialCalendarCacheRepository {
  OfficialCalendarCacheRepository(this._prefs);

  static const _monthsKey = 'official_prayer_calendar_months_v1';
  static const _fetchStateKey = 'official_prayer_calendar_fetch_state_v1';

  final SharedPreferences _prefs;

  Map<String, OfficialMonthCalendar> get months {
    final raw = _prefs.getString(_monthsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        OfficialMonthCalendar.fromJson(value as Map<String, dynamic>),
      ),
    );
  }

  OfficialMonthCalendar? month(String yearMonth) => months[yearMonth];

  Future<void> saveMonth(OfficialMonthCalendar calendar) async {
    final all = months;
    final existing = all[calendar.yearMonth];
    if (existing != null && existing.checksum == calendar.checksum) {
      all[calendar.yearMonth] = OfficialMonthCalendar(
        yearMonth: existing.yearMonth,
        fetchedAt: existing.fetchedAt,
        checkedAt: DateTime.now().toUtc(),
        sourceUrl: existing.sourceUrl,
        baseCity: existing.baseCity,
        parserVersion: existing.parserVersion,
        checksum: existing.checksum,
        validationStatus: existing.validationStatus,
        days: existing.days,
      );
    } else {
      all[calendar.yearMonth] = calendar;
    }
    await _persistMonths(all);
  }

  Future<void> _persistMonths(Map<String, OfficialMonthCalendar> all) async {
    final encoded = jsonEncode(all.map((k, v) => MapEntry(k, v.toJson())));
    await _prefs.setString(_monthsKey, encoded);
  }

  OfficialFetchState get fetchState {
    final raw = _prefs.getString(_fetchStateKey);
    if (raw == null) return const OfficialFetchState();
    return OfficialFetchState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveFetchState(OfficialFetchState state) async {
    await _prefs.setString(_fetchStateKey, jsonEncode(state.toJson()));
  }

  Future<void> pruneOldMonths({required DateTime now}) async {
    final all = months;
    final keep = <String>[];
    final current = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    keep.add(current);
    final prev = DateTime(now.year, now.month - 1, 1);
    keep.add('${prev.year}-${prev.month.toString().padLeft(2, '0')}');
    final next = DateTime(now.year, now.month + 1, 1);
    keep.add('${next.year}-${next.month.toString().padLeft(2, '0')}');

    all.removeWhere((key, _) => !keep.contains(key));
    await _persistMonths(all);
  }
}

class OfficialFetchState {
  const OfficialFetchState({
    this.lastAttemptAt,
    this.lastSuccessAt,
    this.lastResult,
  });

  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String? lastResult;

  Map<String, dynamic> toJson() => {
    'lastAttemptAt': lastAttemptAt?.toUtc().toIso8601String(),
    'lastSuccessAt': lastSuccessAt?.toUtc().toIso8601String(),
    'lastResult': lastResult,
  };

  factory OfficialFetchState.fromJson(Map<String, dynamic> json) {
    return OfficialFetchState(
      lastAttemptAt:
          json['lastAttemptAt'] == null
              ? null
              : DateTime.parse(json['lastAttemptAt'] as String),
      lastSuccessAt:
          json['lastSuccessAt'] == null
              ? null
              : DateTime.parse(json['lastSuccessAt'] as String),
      lastResult: json['lastResult'] as String?,
    );
  }

  OfficialFetchState copyWith({
    DateTime? lastAttemptAt,
    DateTime? lastSuccessAt,
    String? lastResult,
  }) {
    return OfficialFetchState(
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

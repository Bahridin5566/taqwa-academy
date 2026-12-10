import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:taqwa_academy/core/config/app_brand.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';

class ShuroiulamoOfficialProvider {
  ShuroiulamoOfficialProvider({
    http.Client? client,
    this.endpoint = 'https://shuroiulamo.tj/tj/namaz/ntime',
    this.refreshInterval = const Duration(hours: 24),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String endpoint;
  final Duration refreshInterval;

  Future<String> fetchMonthBody({required int year, required int month}) async {
    final response = await _client
        .post(
          Uri.parse(endpoint),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'User-Agent':
                'TaqwaAcademy/1.0 (prayer-times; contact: ${AppBrand.contactEmail})',
          },
          body: {
            'fmonth': month.toString().padLeft(2, '0'),
            'fyear': year.toString(),
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw OfficialProviderException('HTTP ${response.statusCode}');
    }
    return utf8.decode(response.bodyBytes);
  }

  bool shouldSkipFetch({
    required OfficialFetchState state,
    required DateTime now,
    required String yearMonth,
    required bool hasValidCache,
    bool forceRefresh = false,
  }) {
    if (forceRefresh) return false;
    if (!hasValidCache) return false;

    final last = state.lastAttemptAt;
    if (last == null) return false;
    return now.difference(last) < refreshInterval;
  }
}

class OfficialProviderException implements Exception {
  OfficialProviderException(this.message);
  final String message;

  @override
  String toString() => 'OfficialProviderException: $message';
}

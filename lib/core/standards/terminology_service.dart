import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads [assets/standards/terminology.json] for tests and validation only.
/// Does not perform automatic text replacement.
class TerminologyService {
  TerminologyService._();

  static const assetPath = 'assets/standards/terminology.json';

  static TerminologyService? _instance;
  static Map<String, dynamic>? _data;

  static Future<TerminologyService> load() async {
    if (_instance != null) return _instance!;
    final raw = await rootBundle.loadString(assetPath);
    _data = jsonDecode(raw) as Map<String, dynamic>;
    _instance = TerminologyService._();
    return _instance!;
  }

  /// Clears cache — for tests only.
  static void resetForTest() {
    _instance = null;
    _data = null;
  }

  Map<String, dynamic> get data {
    final value = _data;
    if (value == null) {
      throw StateError('TerminologyService not loaded. Call load() first.');
    }
    return value;
  }

  List<Map<String, dynamic>> get terms =>
      (data['terms'] as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  Map<String, dynamic>? termByConceptId(String conceptId) {
    for (final term in terms) {
      if (term['conceptId'] == conceptId) return term;
    }
    return null;
  }

  String statusOf(String conceptId) =>
      termByConceptId(conceptId)?['status'] as String? ?? '';

  bool isEnforceable(String status) =>
      status == 'approved' || status == 'editoriallyApproved';

  bool requiresReligiousReview(String conceptId) =>
      statusOf(conceptId) == 'requiresReligiousReview';

  String? canonicalForm(String conceptId, String locale) {
    final term = termByConceptId(conceptId);
    if (term == null) return null;
    final value = term[locale];
    if (value == null) return null;
    return value is String ? value : null;
  }

  String? singularForm(String conceptId, String locale) {
    final term = termByConceptId(conceptId);
    if (term == null) return null;
    final forms = term['forms'];
    if (forms is Map) {
      final localeForms = forms[locale];
      if (localeForms is Map) {
        return localeForms['singular'] as String?;
      }
    }
    return canonicalForm(conceptId, locale);
  }

  String? pluralForm(String conceptId, String locale) {
    final term = termByConceptId(conceptId);
    if (term == null) return null;
    final forms = term['forms'];
    if (forms is Map) {
      final localeForms = forms[locale];
      if (localeForms is Map) {
        return localeForms['plural'] as String?;
      }
    }
    return null;
  }

  Map<String, List<String>> allowedVariants(String conceptId) {
    final term = termByConceptId(conceptId);
    if (term == null) return {};
    final raw = term['allowedVariants'];
    if (raw is! Map) return {};
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        (value as List<dynamic>).map((e) => e.toString()).toList(),
      ),
    );
  }

  Map<String, List<String>> forbiddenVariants(String conceptId) {
    final term = termByConceptId(conceptId);
    if (term == null) return {};
    final raw = term['forbiddenVariants'];
    if (raw is! Map) return {};
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        (value as List<dynamic>).map((e) => e.toString()).toList(),
      ),
    );
  }

  String? contextNote(String conceptId, {String scope = 'all'}) {
    final term = termByConceptId(conceptId);
    if (term == null) return null;
    final notes = term['contextNotes'];
    if (notes is! Map) return null;
    return notes[scope] as String? ?? notes['all'] as String?;
  }

  List<Map<String, dynamic>> enforceableTerms() =>
      terms.where((t) => isEnforceable(t['status'] as String? ?? '')).toList();

  List<Map<String, dynamic>> religiousReviewTerms() =>
      terms.where((t) => t['status'] == 'requiresReligiousReview').toList();
}

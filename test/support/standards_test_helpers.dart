import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const contentLocales = ['tg', 'ru', 'en', 'uz'];

Future<Map<String, dynamic>> loadJsonAsset(String path) async {
  final raw = await rootBundle.loadString(path);
  return jsonDecode(raw) as Map<String, dynamic>;
}

Map<String, String> loadArbFromDisk(String locale) {
  final path = '${projectRoot()}/lib/l10n/app_$locale.arb';
  final raw = File(path).readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return json.map(
    (key, value) => MapEntry(key, value is String ? value : jsonEncode(value)),
  );
}

Future<Map<String, String>> loadArb(String locale) async =>
    loadArbFromDisk(locale);

List<String> arbStringKeys(Map<String, String> arb) =>
    arb.keys.where((k) => !k.startsWith('@') && !k.startsWith('@@')).toList();

String projectRoot() => Directory.current.path;

List<File> tgUserContentJsonFiles() {
  final root = projectRoot();
  final dir = Directory('$root/assets/content/tg');
  if (!dir.existsSync()) return [];
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList();
}

/// Keys whose values must use Қайд / Қайдҳо for user notes (tg ARB).
const tgUserNoteUiKeys = {
  'myNotes',
  'addNote',
  'favoritesNotes',
  'patienceMyNotesTitle',
  'viewAllNotes',
  'optionalNoteLabel',
  'saveReflections',
  'reflectionsCount',
  'yourReflections',
  'noReflectionsYet',
  'noReflectionsEmptyTitle',
  'noReflectionsEmptyMessage',
  'editReflection',
  'deleteReflection',
  'deleteReflectionMessage',
  'editNote',
  'deleteNote',
  'selfReflectionTitle',
  'myReflections',
  'reflectionDateLabel',
};

/// Forbidden as user-note UI labels in tg (not global substring ban).
const tgUserNoteForbidden = [
  'Заметка',
  'Заметкаҳо',
  'Ёддошт',
  'Ёддоштҳо',
  'Сабтҳо',
];

/// Keys exempt from user-note forbidden scan (editorial / verb / save).
const tgUserNoteKeyAllowlist = {
  'importantNote',
  'save',
  'marked',
  'homeMarkedDays',
  'alreadyMarkedToday',
};

/// Obvious tg UI Russianisms — blocking when found in app_tg.arb values.
const tgBlockingReplacements = {
  'Заметка': 'Қайд',
  'Заметкаҳо': 'Қайдҳо',
  'Раздел': 'Бахш',
  'реаксия': 'вокуниш',
  'реаксияи': 'вокуниши',
  'реаксияҳо': 'вокунишҳо',
  'материал': 'мавод',
  'материалҳо': 'маводҳо',
  'мушкилотиҳо': 'душвориҳо',
};

void expectTerminologyAssetRegistered() {
  expect(
    File('${projectRoot()}/pubspec.yaml').readAsStringSync(),
    contains('assets/standards/terminology.json'),
  );
}

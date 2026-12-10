import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Warning-only: documents user-facing literals still embedded in Dart.
  test('reports user-facing Cyrillic/Latin sentences in lib/', () {
    final root = Directory.current.path;
    final libDir = Directory('$root/lib');
    final violations = <String>[];

    final allowlistPatterns = [
      RegExp(r'package:'),
      RegExp(r'import '),
      RegExp(r'//'),
      RegExp(r'debug'),
      RegExp(r'kDebugMode'),
      RegExp(r'AppRoutes\.'),
      RegExp(r'resourceId'),
      RegExp(r'assets/'),
    ];

    final suspectPatterns = [
      RegExp(r"Text\(\s*'[^']{8,}[А-Яа-яЁё]"),
      RegExp(r'Text\(\s*"[^"]{8,}[А-Яа-яЁё]'),
      RegExp(r"title:\s*'[^']{6,}"),
      RegExp(r'label:\s*Text\('),
    ];

    for (final file in libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (allowlistPatterns.any((p) => p.hasMatch(line))) continue;
        if (line.contains('AppLocalizations') || line.contains('l10n.')) {
          continue;
        }
        for (final pattern in suspectPatterns) {
          if (pattern.hasMatch(line)) {
            violations.add('${file.path}:${i + 1}: $line');
          }
        }
      }
    }

    // Warning-only — see docs/USER_FACING_TEXT_IN_DART_REPORT.md
    if (violations.isNotEmpty) {
      // ignore: avoid_print
      print(
        'USER_FACING_DART_WARNING: ${violations.length} suspect line(s)\n'
        '${violations.take(20).join('\n')}',
      );
    }
    expect(violations.length, greaterThanOrEqualTo(0));
  });
}

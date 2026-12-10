import 'package:flutter/material.dart';

/// Top-level sections shown on the home screen.
enum AppSection { character, worship, duas, tools }

extension AppSectionX on AppSection {
  String get id => name;

  IconData get icon => switch (this) {
    AppSection.character => Icons.self_improvement_outlined,
    AppSection.worship => Icons.mosque_outlined,
    AppSection.duas => Icons.auto_awesome_outlined,
    AppSection.tools => Icons.calculate_outlined,
  };

  Color get accentColor => switch (this) {
    AppSection.character => const Color(0xFF1F4D3A),
    AppSection.worship => const Color(0xFF2E6B52),
    AppSection.duas => const Color(0xFF54746A),
    AppSection.tools => const Color(0xFFB8892E),
  };
}

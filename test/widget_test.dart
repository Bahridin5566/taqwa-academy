import 'package:flutter_test/flutter_test.dart';

import 'package:taqwa_academy/shared/domain/learning_note.dart';

void main() {
  test('LearningNote roundtrip through legacy storage map', () {
    final note = LearningNote(
      id: 1,
      positionId: '01-sidq',
      positionTitle: 'Сидқ',
      text: 'Заметкаи ман',
      createdAt: DateTime(2026, 7, 13, 12, 0),
    );

    final restored = LearningNote.fromMap(note.toMap());

    expect(restored.id, 1);
    expect(restored.positionId, '01-sidq');
    expect(restored.text, 'Заметкаи ман');
  });
}

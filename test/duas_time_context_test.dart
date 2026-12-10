import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';
import 'package:taqwa_academy/features/duas/domain/duas_time_context.dart';

void main() {
  test('resolveDuaOfDayItemId prefers after prayer slot', () {
    const catalog = DuasCatalog(
      sections: [],
      duaOfDayPriority: [
        DuaOfDayPriority(slot: DuaTimeSlot.afterPrayer, itemId: 'istighfar_3'),
        DuaOfDayPriority(slot: DuaTimeSlot.morning, itemId: 'morning_adhkar'),
      ],
    );
    final context = DuasTimeContext(
      activeSlots: {DuaTimeSlot.afterPrayer, DuaTimeSlot.morning},
    );
    expect(
      resolveDuaOfDayItemId(catalog: catalog, context: context),
      'istighfar_3',
    );
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/duas/data/duas_content_service.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const entry = DuaEntry(
    arabic: 'test',
    transliteration: 'test',
    translation: 'test',
  );

  DuaItemContent physical(String id) => DuaItemContent(
        id: id,
        status: 'available',
        source: 'test',
        entries: const [entry],
      );

  DuaItemContent collection(String id, List<String> itemIds) => DuaItemContent(
        id: id,
        status: 'available',
        source: 'test',
        entries: const [],
        kind: DuaItemKind.collection,
        itemIds: itemIds,
      );

  DuaItemContent collectionReference(
    String id,
    String relatedCollectionId,
  ) =>
      DuaItemContent(
        id: id,
        status: 'available',
        source: 'test',
        entries: const [],
        kind: DuaItemKind.collectionReference,
        relatedCollectionId: relatedCollectionId,
      );

  Future<DuaItemContent?> Function(String id) loader(
    Map<String, DuaItemContent> items,
  ) {
    return (String id) async => items[id];
  }

  group('resolveCollectionItemIds cycle protection', () {
    late DuasContentService service;

    setUp(() {
      service = DuasContentService(locale: const Locale('ru'));
    });

    test('self-reference A -> A stops without duplicate ids', () async {
      final items = {
        'cycle_a': collection('cycle_a', ['leaf_1', 'cycle_a']),
        'leaf_1': physical('leaf_1'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['cycle_a']!,
        loader(items),
      );

      expect(result, ['leaf_1']);
    });

    test('mutual cycle A -> B -> A preserves non-cyclic order', () async {
      final items = {
        'cycle_a': collection('cycle_a', ['cycle_b', 'leaf_a']),
        'cycle_b': collection('cycle_b', ['cycle_a', 'leaf_b']),
        'leaf_a': physical('leaf_a'),
        'leaf_b': physical('leaf_b'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['cycle_a']!,
        loader(items),
      );

      expect(result, ['leaf_b', 'leaf_a']);
    });

    test('nested collection cycle A -> B -> C -> A', () async {
      final items = {
        'cycle_a': collection('cycle_a', ['cycle_b', 'leaf_a']),
        'cycle_b': collection('cycle_b', ['cycle_c', 'leaf_b']),
        'cycle_c': collection('cycle_c', ['cycle_a', 'leaf_c']),
        'leaf_a': physical('leaf_a'),
        'leaf_b': physical('leaf_b'),
        'leaf_c': physical('leaf_c'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['cycle_a']!,
        loader(items),
      );

      expect(result, ['leaf_c', 'leaf_b', 'leaf_a']);
    });

    test('nested collections without cycle keep order', () async {
      final items = {
        'outer': collection('outer', ['inner', 'leaf_outer']),
        'inner': collection('inner', ['leaf_inner_1', 'leaf_inner_2']),
        'leaf_outer': physical('leaf_outer'),
        'leaf_inner_1': physical('leaf_inner_1'),
        'leaf_inner_2': physical('leaf_inner_2'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['outer']!,
        loader(items),
      );

      expect(result, ['leaf_inner_1', 'leaf_inner_2', 'leaf_outer']);
    });

    test('collectionReference without cycle expands target items', () async {
      final items = {
        'wrapper': collectionReference('wrapper', 'target'),
        'target': collection('target', ['leaf_1', 'leaf_2']),
        'leaf_1': physical('leaf_1'),
        'leaf_2': physical('leaf_2'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['wrapper']!,
        loader(items),
      );

      expect(result, ['leaf_1', 'leaf_2']);
    });

    test('collectionReference cycle wrapper -> target -> wrapper', () async {
      final items = {
        'wrapper': collectionReference('wrapper', 'target'),
        'target': collection('target', ['leaf_1', 'wrapper']),
        'leaf_1': physical('leaf_1'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['wrapper']!,
        loader(items),
      );

      expect(result, ['leaf_1']);
    });

    test('reference physical items still resolve unchanged', () async {
      final items = {
        'outer': collection('outer', ['ref_item', 'leaf']),
        'ref_item': DuaItemContent(
          id: 'ref_item',
          status: 'available',
          source: 'test',
          entries: const [],
          kind: DuaItemKind.reference,
          relatedDuaId: 'physical_target',
        ),
        'physical_target': physical('physical_target'),
        'leaf': physical('leaf'),
      };

      final result = await service.resolveCollectionItemIdsWithLoader(
        items['outer']!,
        loader(items),
      );

      expect(result, ['ref_item', 'leaf']);
    });
  });
}

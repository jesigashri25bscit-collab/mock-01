import 'package:flutter_test/flutter_test.dart';
import 'package:preserva/models/preservation_entry.dart';
import 'package:preserva/utils/entry_utils.dart';

PreservationEntry _entry({
  required String id,
  required String title,
  required String method,
  String region = 'Provence',
  String era = '19th century',
  List<String> ingredients = const <String>['sea salt'],
  List<String> steps = const <String>['Mix well'],
}) {
  return PreservationEntry(
    id: id,
    title: title,
    method: method,
    region: region,
    era: era,
    summary: 'A traditional preservation guide.',
    ingredients: ingredients,
    steps: steps,
    storageLife: 'Six months',
    safetyNotes: 'Keep submerged in brine.',
    sourceNote: 'Family recipe.',
  );
}

void main() {
  group('matchesQuery', () {
    final PreservationEntry entry = _entry(
      id: 'ferment-1',
      title: 'Garden Sauerkraut',
      method: 'Fermenting',
      region: 'Alsace',
      era: '18th century',
      ingredients: const <String>['cabbage', 'sea salt'],
    );

    test('returns true for an empty query', () {
      expect(matchesQuery(entry, ''), isTrue);
      expect(matchesQuery(entry, '   '), isTrue);
    });

    test('matches title, region, era, method, and ingredients', () {
      expect(matchesQuery(entry, 'SAUERKRAUT'), isTrue);
      expect(matchesQuery(entry, 'alsace'), isTrue);
      expect(matchesQuery(entry, '18TH CENTURY'), isTrue);
      expect(matchesQuery(entry, 'fermenting'), isTrue);
      expect(matchesQuery(entry, '  SEA   SALT  '), isTrue);
    });

    test('returns false when nothing matches', () {
      expect(matchesQuery(entry, 'smoked paprika'), isFalse);
    });
  });

  group('filterEntries', () {
    final List<PreservationEntry> entries = <PreservationEntry>[
      _entry(
        id: 'a',
        title: 'Salt Beans',
        method: 'Curing',
        ingredients: const <String>['salt'],
      ),
      _entry(
        id: 'b',
        title: 'Sun Dried Tomatoes',
        method: 'Drying',
        ingredients: const <String>['tomatoes'],
      ),
      _entry(
        id: 'c',
        title: 'Salt Pickles',
        method: 'Pickling',
        ingredients: const <String>['vinegar', 'salt'],
      ),
    ];

    test('filters by query and method', () {
      final List<PreservationEntry> result = filterEntries(
        entries,
        query: 'salt',
        method: 'Curing',
      );

      expect(result.map((PreservationEntry entry) => entry.id), <String>['a']);
    });

    test('treats All and empty methods as no method filter', () {
      expect(filterEntries(entries, method: 'All'), hasLength(3));
      expect(filterEntries(entries, method: ''), hasLength(3));
    });

    test('filters by favorite ids when favoritesOnly is true', () {
      final List<PreservationEntry> result = filterEntries(
        entries,
        favoritesOnly: true,
        favoriteIds: <String>{'b', 'c'},
      );

      expect(
        result.map((PreservationEntry entry) => entry.id),
        <String>['b', 'c'],
      );
    });
  });

  group('groupByMethod', () {
    test('groups entries by method and preserves insertion order', () {
      final List<PreservationEntry> entries = <PreservationEntry>[
        _entry(id: 'a', title: 'A', method: 'Drying'),
        _entry(id: 'b', title: 'B', method: 'Curing'),
        _entry(id: 'c', title: 'C', method: 'Drying'),
      ];

      final Map<String, List<PreservationEntry>> grouped =
          groupByMethod(entries);

      expect(grouped.keys.toList(), <String>['Drying', 'Curing']);
      expect(
        grouped['Drying']!.map((PreservationEntry entry) => entry.id),
        <String>['a', 'c'],
      );
      expect(
        grouped['Curing']!.map((PreservationEntry entry) => entry.id),
        <String>['b'],
      );
    });

    test('returns an empty map for no entries', () {
      expect(groupByMethod(<PreservationEntry>[]), isEmpty);
    });
  });

  group('getMatchLabels', () {
    final PreservationEntry entry = _entry(
      id: 'pickles-1',
      title: 'Spiced Vinegar Pickles',
      method: 'Pickling',
      region: 'Mediterranean',
      ingredients: const <String>['cucumbers', 'sea salt', 'vinegar'],
    );

    test('identifies matched food name, ingredient, region, and method', () {
      expect(getMatchLabels(entry, ''), isEmpty);
      expect(getMatchLabels(entry, 'cucumbers'), <String>[
        'Ingredient: cucumbers',
      ]);
      expect(getMatchLabels(entry, 'mediterranean'), <String>['Region']);
      expect(getMatchLabels(entry, 'pickling'), contains('Method: Pickling'));
      expect(getMatchLabels(entry, 'vinegar'), contains('Name'));
    });
  });
}

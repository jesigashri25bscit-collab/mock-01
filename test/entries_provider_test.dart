import 'package:flutter_test/flutter_test.dart';
import 'package:preserva/models/preservation_entry.dart';
import 'package:preserva/providers/entries_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('EntriesProvider favourites persistence', () {
    test('saves, removes, and persists favourites across app restarts',
        () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final EntriesProvider provider = EntriesProvider(preferences: prefs);

      await provider.syncUser('user-alice');
      expect(provider.favorites, isEmpty);

      provider.toggleFavorite('lacto-fermentation');
      provider.toggleFavorite('sun-drying');
      expect(provider.isFavorite('lacto-fermentation'), isTrue);
      expect(provider.isFavorite('sun-drying'), isTrue);
      expect(provider.favorites, hasLength(2));

      // Wait briefly for the async write queue to flush to SharedPreferences.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Simulate closing and reopening the app with a fresh provider instance.
      final EntriesProvider reopened = EntriesProvider(preferences: prefs);
      await reopened.syncUser('user-alice');
      expect(reopened.isFavorite('lacto-fermentation'), isTrue);
      expect(reopened.isFavorite('sun-drying'), isTrue);
      expect(reopened.favorites, hasLength(2));

      // Remove one favourite and verify persistence again.
      reopened.toggleFavorite('sun-drying');
      expect(reopened.isFavorite('sun-drying'), isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final EntriesProvider reopenedAgain = EntriesProvider(preferences: prefs);
      await reopenedAgain.syncUser('user-alice');
      expect(reopenedAgain.isFavorite('lacto-fermentation'), isTrue);
      expect(reopenedAgain.isFavorite('sun-drying'), isFalse);
      expect(reopenedAgain.favorites, hasLength(1));
    });

    test('isolates favourites per logged-in user', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final EntriesProvider provider = EntriesProvider(preferences: prefs);

      await provider.syncUser('user-alice');
      provider.toggleFavorite('pickling-in-vinegar');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await provider.syncUser('user-bob');
      expect(provider.isFavorite('pickling-in-vinegar'), isFalse);
      provider.toggleFavorite('smoking');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await provider.syncUser('user-alice');
      expect(provider.isFavorite('pickling-in-vinegar'), isTrue);
      expect(provider.isFavorite('smoking'), isFalse);
    });

    test('persists custom entries alongside favourites', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final EntriesProvider provider = EntriesProvider(preferences: prefs);

      await provider.syncUser('user-alice');
      provider.addEntry(
        const PreservationEntry(
          id: 'my-family-pickles',
          title: 'Grandma Mango Pickle',
          method: 'Pickling',
          region: 'Southern India',
          era: '20th century',
          summary: 'Sun-matured mango pickle with mustard oil.',
          ingredients: <String>['raw mango', 'salt', 'mustard oil'],
          steps: <String>['Dice mango', 'Mix spices', 'Cure in sun'],
          storageLife: 'One year',
          safetyNotes: 'Use dry spoons only.',
          sourceNote: 'Family notebook.',
        ),
      );
      provider.toggleFavorite('my-family-pickles');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final EntriesProvider reopened = EntriesProvider(preferences: prefs);
      await reopened.syncUser('user-alice');
      expect(reopened.isCustomEntry('my-family-pickles'), isTrue);
      expect(reopened.isFavorite('my-family-pickles'), isTrue);
    });
  });
}

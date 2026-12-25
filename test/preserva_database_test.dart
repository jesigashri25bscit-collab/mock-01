import 'package:flutter_test/flutter_test.dart';
import 'package:preserva/models/preservation_entry.dart';
import 'package:preserva/services/preserva_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('PreservaDatabase', () {
    const PreservationEntry validEntry = PreservationEntry(
      id: 'kerala-uppumanga',
      title: 'Uppumanga',
      method: 'Pickling',
      region: 'Kerala',
      era: '19th century',
      summary: 'Tender green mangoes preserved in saturated brine.',
      ingredients: <String>['tender mangoes', 'sea salt', 'boiled water'],
      steps: <String>['Wash mangoes', 'Prepare brine', 'Seal in bharani jar'],
      storageLife: 'One year',
      safetyNotes: 'Keep mangoes fully submerged.',
      sourceNote: 'Family bharani ledger.',
    );

    test('initializes schema version metadata', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreservaDatabase db = PreservaDatabase(preferences: prefs);

      expect(await db.getSchemaVersion(), PreservaDatabase.currentSchemaVersion);
    });

    test('validates food entries and rejects incomplete instructions',
        () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreservaDatabase db = PreservaDatabase(preferences: prefs);

      const PreservationEntry invalidEntry = PreservationEntry(
        id: 'bad',
        title: 'Hi',
        method: 'Pickling',
        region: 'Kerala',
        era: '',
        summary: '',
        ingredients: <String>[],
        steps: <String>[],
        storageLife: '',
        safetyNotes: '',
        sourceNote: '',
      );

      await expectLater(
        db.writeUserEntries('user-1', <PreservationEntry>[invalidEntry]),
        throwsA(isA<PreservaDatabaseException>()),
      );
    });

    test('validates and stores user profiles, entries, and favourites',
        () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreservaDatabase db = PreservaDatabase(preferences: prefs);

      await expectLater(
        db.writeUsers(<Map<String, dynamic>>[
          <String, dynamic>{'id': 'u1', 'name': 'A', 'email': 'not-an-email'},
        ]),
        throwsA(isA<PreservaDatabaseException>()),
      );

      await db.writeUsers(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'u1',
          'name': 'Meera Nair',
          'email': 'meera@example.com',
          'region': 'Kerala',
        },
      ]);
      await db.writeUserEntries('u1', <PreservationEntry>[validEntry]);
      await db.writeUserFavorites('u1', <String>{'kerala-uppumanga'});

      final List<Map<String, dynamic>> users = await db.readUsers();
      final List<PreservationEntry> entries = await db.readUserEntries('u1');
      final Set<String> favorites = await db.readUserFavorites('u1');

      expect(users, hasLength(1));
      expect(users.first['name'], 'Meera Nair');
      expect(entries, hasLength(1));
      expect(entries.first.title, 'Uppumanga');
      expect(favorites, contains('kerala-uppumanga'));
    });

    test('exports and restores validated JSON backups', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreservaDatabase db = PreservaDatabase(preferences: prefs);

      await db.writeUserEntries('u1', <PreservationEntry>[validEntry]);
      await db.writeUserFavorites('u1', <String>{'kerala-uppumanga'});

      final String backup = await db.exportUserBackup('u1');

      await db.importUserBackup('u2', backup);
      final List<PreservationEntry> restoredEntries =
          await db.readUserEntries('u2');
      final Set<String> restoredFavs = await db.readUserFavorites('u2');

      expect(restoredEntries, hasLength(1));
      expect(restoredEntries.first.id, 'kerala-uppumanga');
      expect(restoredFavs, contains('kerala-uppumanga'));

      await expectLater(
        db.importUserBackup('u2', '{not valid json'),
        throwsA(isA<PreservaDatabaseException>()),
      );
    });
  });
}

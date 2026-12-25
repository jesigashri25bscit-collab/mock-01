import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/preservation_entry.dart';
import '../utils/validation.dart';

/// Raised when a database read, write, or validation operation fails.
class PreservaDatabaseException implements Exception {
  const PreservaDatabaseException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Offline-first persistent database layer for **Preserva**.
///
/// Stores versioned JSON collections inside [SharedPreferences] so the exact
/// same database works seamlessly across Android, Web, Windows, iOS, and Linux
/// without native binary friction:
/// - `users` — user profiles & credential hashes
/// - `entries_<userId>` — custom food entries & preservation instructions
/// - `favorites_<userId>` — saved favourite food entry IDs
/// - `preserva_db_meta` — schema version & migration timestamp
class PreservaDatabase {
  PreservaDatabase({SharedPreferences? preferences})
      : _preferences = preferences;

  static const int currentSchemaVersion = 1;
  static const String _metaKey = 'preserva_db_meta';
  static const String _usersKey = 'preserva_registered_users';

  static String _entriesKey(String userId) => 'custom_entries_$userId';
  static String _favoritesKey(String userId) => 'favorites_$userId';

  SharedPreferences? _preferences;
  bool _initialized = false;

  Future<SharedPreferences> _store() async {
    try {
      final SharedPreferences prefs =
          _preferences ??= await SharedPreferences.getInstance();
      if (!_initialized) {
        await _ensureSchema(prefs);
        _initialized = true;
      }
      return prefs;
    } catch (error) {
      throw PreservaDatabaseException(
        'Could not open local Preserva database.',
        cause: error,
      );
    }
  }

  Future<void> _ensureSchema(SharedPreferences prefs) async {
    final String? rawMeta = prefs.getString(_metaKey);
    if (rawMeta == null || rawMeta.isEmpty) {
      final Map<String, dynamic> meta = <String, dynamic>{
        'schemaVersion': currentSchemaVersion,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      };
      await prefs.setString(_metaKey, jsonEncode(meta));
    }
  }

  /// Returns the persisted database schema version.
  Future<int> getSchemaVersion() async {
    final SharedPreferences prefs = await _store();
    final String? rawMeta = prefs.getString(_metaKey);
    if (rawMeta == null || rawMeta.isEmpty) {
      return currentSchemaVersion;
    }
    try {
      final Object? decoded = jsonDecode(rawMeta);
      if (decoded is Map<String, dynamic> &&
          decoded['schemaVersion'] is int) {
        return decoded['schemaVersion'] as int;
      }
      return currentSchemaVersion;
    } on FormatException {
      return currentSchemaVersion;
    }
  }

  /// Validates a food preservation entry (including preservation instructions).
  static String? validateEntry(PreservationEntry entry) {
    final String title = entry.title.trim();
    if (title.length < 3) {
      return 'Title must be at least 3 characters.';
    }
    if (entry.method.trim().isEmpty) {
      return 'Preservation method is required.';
    }
    final List<String> validSteps = entry.steps
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();
    if (validSteps.isEmpty) {
      return 'At least one preservation instruction step is required.';
    }
    return null;
  }

  /// Validates a user profile map before persisting.
  static String? validateUserProfile(Map<String, dynamic> record) {
    final String? nameError = Validation.name(record['name']?.toString());
    if (nameError != null) {
      return nameError;
    }
    final String? emailError = Validation.email(record['email']?.toString());
    if (emailError != null) {
      return emailError;
    }
    return null;
  }

  /// Reads all stored user profile records, safely skipping corrupted data.
  Future<List<Map<String, dynamic>>> readUsers() async {
    final SharedPreferences prefs = await _store();
    final String? raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) {
      return <Map<String, dynamic>>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <Map<String, dynamic>>[];
      }
      return decoded.whereType<Map<String, dynamic>>().toList();
    } on FormatException {
      return <Map<String, dynamic>>[];
    }
  }

  /// Validates and persists the complete user profile collection.
  Future<void> writeUsers(List<Map<String, dynamic>> users) async {
    for (final Map<String, dynamic> user in users) {
      final String? error = validateUserProfile(user);
      if (error != null) {
        throw PreservaDatabaseException(error);
      }
    }
    try {
      final SharedPreferences prefs = await _store();
      await prefs.setString(_usersKey, jsonEncode(users));
    } catch (error) {
      if (error is PreservaDatabaseException) {
        rethrow;
      }
      throw PreservaDatabaseException(
        'Failed to save user profiles.',
        cause: error,
      );
    }
  }

  /// Reads all custom food entries & preservation instructions for [userId].
  Future<List<PreservationEntry>> readUserEntries(String userId) async {
    _assertValidUserId(userId);
    final SharedPreferences prefs = await _store();
    final String? raw = prefs.getString(_entriesKey(userId));
    if (raw == null || raw.isEmpty) {
      return <PreservationEntry>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <PreservationEntry>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PreservationEntry.fromJson)
          .where((PreservationEntry entry) => validateEntry(entry) == null)
          .toList();
    } on FormatException {
      return <PreservationEntry>[];
    }
  }

  /// Validates and persists custom food entries & instructions for [userId].
  Future<void> writeUserEntries(
    String userId,
    List<PreservationEntry> entries,
  ) async {
    _assertValidUserId(userId);
    for (final PreservationEntry entry in entries) {
      final String? error = validateEntry(entry);
      if (error != null) {
        throw PreservaDatabaseException(error);
      }
    }
    try {
      final SharedPreferences prefs = await _store();
      final String encoded = jsonEncode(
        entries.map((PreservationEntry e) => e.toJson()).toList(),
      );
      await prefs.setString(_entriesKey(userId), encoded);
    } catch (error) {
      if (error is PreservaDatabaseException) {
        rethrow;
      }
      throw PreservaDatabaseException(
        'Failed to save food entries.',
        cause: error,
      );
    }
  }

  /// Reads saved favourite IDs for [userId].
  Future<Set<String>> readUserFavorites(String userId) async {
    _assertValidUserId(userId);
    final SharedPreferences prefs = await _store();
    final String? raw = prefs.getString(_favoritesKey(userId));
    if (raw == null || raw.isEmpty) {
      return <String>{};
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return <String>{};
      }
      return decoded
          .whereType<String>()
          .map((String id) => id.trim())
          .where((String id) => id.isNotEmpty)
          .toSet();
    } on FormatException {
      return <String>{};
    }
  }

  /// Persists saved favourite IDs for [userId].
  Future<void> writeUserFavorites(
    String userId,
    Set<String> favoriteIds,
  ) async {
    _assertValidUserId(userId);
    final List<String> cleaned = favoriteIds
        .map((String id) => id.trim())
        .where((String id) => id.isNotEmpty)
        .toList();
    try {
      final SharedPreferences prefs = await _store();
      await prefs.setString(_favoritesKey(userId), jsonEncode(cleaned));
    } catch (error) {
      if (error is PreservaDatabaseException) {
        rethrow;
      }
      throw PreservaDatabaseException(
        'Failed to save favourites.',
        cause: error,
      );
    }
  }

  /// Exports a portable JSON backup of a user's entries and favourites.
  Future<String> exportUserBackup(String userId) async {
    _assertValidUserId(userId);
    final List<PreservationEntry> entries = await readUserEntries(userId);
    final Set<String> favorites = await readUserFavorites(userId);
    return jsonEncode(<String, dynamic>{
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'userId': userId,
      'entries': entries.map((PreservationEntry e) => e.toJson()).toList(),
      'favorites': favorites.toList(),
    });
  }

  /// Validates and restores a JSON backup created by [exportUserBackup].
  Future<void> importUserBackup(String userId, String jsonPayload) async {
    _assertValidUserId(userId);
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonPayload);
    } on FormatException catch (error) {
      throw PreservaDatabaseException(
        'Invalid backup JSON format.',
        cause: error,
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const PreservaDatabaseException(
        'Backup data must be a JSON object.',
      );
    }

    final Object? rawEntries = decoded['entries'];
    final List<PreservationEntry> entries = <PreservationEntry>[];
    if (rawEntries is List<dynamic>) {
      for (final dynamic item in rawEntries) {
        if (item is Map<String, dynamic>) {
          final PreservationEntry parsed = PreservationEntry.fromJson(item);
          final String? error = validateEntry(parsed);
          if (error != null) {
            throw PreservaDatabaseException('Invalid entry in backup: $error');
          }
          entries.add(parsed);
        }
      }
    }

    final Set<String> favorites = decoded['favorites'] is List<dynamic>
        ? (decoded['favorites'] as List<dynamic>).whereType<String>().toSet()
        : <String>{};

    await writeUserEntries(userId, entries);
    await writeUserFavorites(userId, favorites);
  }

  void _assertValidUserId(String userId) {
    if (userId.trim().isEmpty) {
      throw const PreservaDatabaseException('User ID cannot be empty.');
    }
  }
}

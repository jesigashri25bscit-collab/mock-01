import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/preservation_entries.dart';
import '../models/preservation_entry.dart';
import '../services/preserva_database.dart';

class EntriesProvider extends ChangeNotifier {
  EntriesProvider({
    SharedPreferences? preferences,
    PreservaDatabase? database,
    List<PreservationEntry>? seedEntries,
  })  : _database = database ?? PreservaDatabase(preferences: preferences),
        _seedEntries = List<PreservationEntry>.from(
          seedEntries ?? preservationEntries,
        ),
        _seedIds = (seedEntries ?? preservationEntries)
            .map((PreservationEntry entry) => entry.id)
            .toSet(),
        _entries = List<PreservationEntry>.from(
          seedEntries ?? preservationEntries,
        );

  static const List<String> entryMethods = <String>[
    'Fermenting',
    'Drying',
    'Curing',
    'Smoking',
    'Cold Storage',
    'Pickling',
  ];

  static const List<String> filterMethods = <String>[
    'All',
    'Fermenting',
    'Drying',
    'Curing',
    'Smoking',
    'Cold Storage',
    'Pickling',
  ];

  final PreservaDatabase _database;
  final List<PreservationEntry> _seedEntries;
  final Set<String> _seedIds;
  List<PreservationEntry> _entries;
  int _idCounter = 0;
  final List<PreservationEntry> _customEntries = <PreservationEntry>[];
  final Set<String> _favoriteIds = <String>{};
  String? _activeUserId;
  int _loadGeneration = 0;
  bool _isSyncing = false;
  String? _lastError;
  Future<void> _writeQueue = Future<void>.value();

  String? get lastError => _lastError;

  List<PreservationEntry> get entries =>
      List<PreservationEntry>.unmodifiable(_entries);

  List<PreservationEntry> get favorites => List<PreservationEntry>.unmodifiable(
        _entries.where((PreservationEntry entry) => isFavorite(entry.id)).toList(),
      );

  bool get isSyncing => _isSyncing;

  Set<String> get favoriteIds => Set<String>.unmodifiable(_favoriteIds);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  bool isCustomEntry(String id) => _customEntries.any(
        (PreservationEntry entry) => entry.id == id,
      );

  Future<void> syncUser(String? userId) async {
    if (_activeUserId == userId) {
      return;
    }

    _activeUserId = userId;
    final int generation = ++_loadGeneration;
    _customEntries.clear();
    _favoriteIds.clear();
    _rebuildEntries();
    _isSyncing = userId != null;
    notifyListeners();

    if (userId == null) {
      return;
    }

    try {
      await _loadForUser(userId, generation);
      _lastError = null;
    } on PreservaDatabaseException catch (error) {
      if (generation == _loadGeneration) {
        _lastError = error.message;
        _isSyncing = false;
        notifyListeners();
      }
    } catch (_) {
      if (generation == _loadGeneration) {
        _lastError = 'Failed to load saved preservation data.';
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    final String? userId = _activeUserId;
    if (userId == null) {
      return;
    }

    final int generation = ++_loadGeneration;
    _isSyncing = true;
    notifyListeners();

    try {
      await _loadForUser(userId, generation);
      _lastError = null;
    } on PreservaDatabaseException catch (error) {
      if (generation == _loadGeneration) {
        _lastError = error.message;
        _isSyncing = false;
        notifyListeners();
      }
    } catch (_) {
      if (generation == _loadGeneration) {
        _lastError = 'Failed to refresh preservation data.';
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  void addEntry(PreservationEntry entry) {
    final String requestedId = entry.id.trim();
    final bool needsNewId = requestedId.isEmpty ||
        _seedIds.contains(requestedId) ||
        _customEntries.any(
          (PreservationEntry existing) => existing.id == requestedId,
        );
    final PreservationEntry safeEntry = entry.copyWith(
      id: needsNewId ? _nextCustomId() : requestedId,
    );

    final int customIndex = _customEntries.indexWhere(
      (PreservationEntry existing) => existing.id == safeEntry.id,
    );
    if (customIndex == -1) {
      _customEntries.add(safeEntry);
    } else {
      _customEntries[customIndex] = safeEntry;
    }
    _rebuildEntries();
    _queuePersist(_persistCustomEntries);
    notifyListeners();
  }

  void updateEntry(PreservationEntry entry) {
    final int index = _entries.indexWhere(
      (PreservationEntry existing) => existing.id == entry.id,
    );
    if (index == -1) {
      return;
    }

    final int customIndex = _customEntries.indexWhere(
      (PreservationEntry existing) => existing.id == entry.id,
    );
    if (customIndex == -1) {
      _entries[index] = entry;
      notifyListeners();
      return;
    }

    _customEntries[customIndex] = entry;
    _rebuildEntries();
    _queuePersist(_persistCustomEntries);
    notifyListeners();
  }

  void deleteEntry(String id) {
    final int previousEntriesLength = _entries.length;
    _entries.removeWhere(
      (PreservationEntry entry) => entry.id == id,
    );
    final bool removedFromEntries = _entries.length < previousEntriesLength;

    final int previousCustomLength = _customEntries.length;
    _customEntries.removeWhere(
      (PreservationEntry entry) => entry.id == id,
    );
    final bool removedFromCustom = _customEntries.length < previousCustomLength;

    final bool removedFavorite = _favoriteIds.remove(id);

    if (!removedFromEntries && !removedFromCustom && !removedFavorite) {
      return;
    }

    if (removedFromCustom) {
      _queuePersist(_persistCustomEntries);
    }
    if (removedFavorite) {
      _queuePersist(_persistFavorites);
    }
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final bool exists = _entries.any(
      (PreservationEntry entry) => entry.id == id,
    );
    if (!exists) {
      return;
    }

    if (!_favoriteIds.remove(id)) {
      _favoriteIds.add(id);
    }
    _queuePersist(_persistFavorites);
    notifyListeners();
  }

  String _nextCustomId() {
    String id;
    do {
      _idCounter += 1;
      id = 'custom-${DateTime.now().microsecondsSinceEpoch}-'
          '${_idCounter.toRadixString(36)}';
    } while (_seedIds.contains(id) ||
        _customEntries.any((PreservationEntry entry) => entry.id == id));
    return id;
  }

  void _rebuildEntries() {
    _entries = List<PreservationEntry>.from(_seedEntries);
    final Set<String> entryIds =
        _entries.map((PreservationEntry entry) => entry.id).toSet();

    for (final PreservationEntry entry in _customEntries) {
      if (_seedIds.contains(entry.id)) {
        continue;
      }
      if (entryIds.contains(entry.id)) {
        final int index = _entries.indexWhere(
          (PreservationEntry existing) => existing.id == entry.id,
        );
        _entries[index] = entry;
      } else {
        _entries.add(entry);
        entryIds.add(entry.id);
      }
    }
  }

  Future<void> _loadForUser(String userId, int generation) async {
    final List<PreservationEntry> decodedEntries =
        await _database.readUserEntries(userId);
    final Set<String> storedFavorites =
        await _database.readUserFavorites(userId);

    if (generation != _loadGeneration || _activeUserId != userId) {
      return;
    }

    final Map<String, String> remappedIds = <String, String>{};
    _customEntries.clear();
    for (final PreservationEntry decodedEntry in decodedEntries) {
      final String requestedId = decodedEntry.id.trim();
      String id = requestedId;
      if (id.isEmpty ||
          _seedIds.contains(id) ||
          _customEntries.any(
            (PreservationEntry existing) => existing.id == id,
          )) {
        id = _nextCustomId();
        if (requestedId.isNotEmpty) {
          remappedIds[requestedId] = id;
        }
      }
      _customEntries.add(decodedEntry.copyWith(id: id));
    }

    final Set<String> favorites =
        storedFavorites.map((String id) => remappedIds[id] ?? id).toSet();
    _rebuildEntries();

    final Set<String> entryIds =
        _entries.map((PreservationEntry entry) => entry.id).toSet();
    _favoriteIds
      ..clear()
      ..addAll(favorites.where((String id) => entryIds.contains(id)));
    _isSyncing = false;
    notifyListeners();
  }

  void _queuePersist(Future<void> Function() operation) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        await operation();
        _lastError = null;
      } on PreservaDatabaseException catch (error) {
        _lastError = error.message;
        notifyListeners();
      } catch (_) {
        _lastError = 'Could not save changes to local storage.';
        notifyListeners();
      }
    });
    unawaited(_writeQueue);
  }

  Future<void> _persistCustomEntries() async {
    final String? userId = _activeUserId;
    if (userId == null) {
      return;
    }
    await _database.writeUserEntries(
      userId,
      List<PreservationEntry>.from(_customEntries),
    );
  }

  Future<void> _persistFavorites() async {
    final String? userId = _activeUserId;
    if (userId == null) {
      return;
    }
    await _database.writeUserFavorites(
      userId,
      Set<String>.from(_favoriteIds),
    );
  }
}

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/validation.dart';

String _readJsonString(Object? value) => value?.toString() ?? '';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.region = '',
    this.bio = '',
    this.createdAt = '',
    this.passwordHash = '',
    this.salt = '',
    this.hashIterations = 0,
    this.hashVersion = 2,
  });

  final String id;
  final String name;
  final String email;
  final String region;
  final String bio;
  final String createdAt;
  final String passwordHash;
  final String salt;
  final int hashIterations;
  final int hashVersion;

  Map<String, dynamic> toJson({bool includeCredentials = false}) {
    final Map<String, dynamic> data = <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'region': region,
      'bio': bio,
      'createdAt': createdAt,
    };
    if (includeCredentials) {
      data['passwordHash'] = passwordHash;
      data['salt'] = salt;
      data['hashIterations'] = hashIterations;
      data['hashVersion'] = hashVersion;
    }
    return data;
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final String email = _readJsonString(json['email']);
    final String storedId = _readJsonString(json['id']);
    final Object? rawVersion = json['hashVersion'];
    final Object? rawIterations = json['hashIterations'];
    return AuthUser(
      id: storedId.isNotEmpty ? storedId : email.toLowerCase(),
      name: _readJsonString(json['name']),
      email: email,
      region: _readJsonString(json['region']),
      bio: _readJsonString(json['bio']),
      createdAt: _readJsonString(json['createdAt']),
      passwordHash: json['passwordHash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      hashIterations: rawIterations is int ? rawIterations : 0,
      hashVersion: rawVersion is int ? rawVersion : 1,
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum AuthStatus { initializing, authenticated, unauthenticated }

/// Local authentication provider with:
/// - No hardcoded credentials and no plain-text password storage
/// - Per-user 32-byte cryptographically random salts
/// - Iterated HMAC-SHA256 key stretching (v2) with constant-time comparison
/// - Opaque, expiring session tokens (revoked on logout & password reset)
class AuthProvider extends ChangeNotifier {
  AuthProvider({SharedPreferences? preferences}) : _preferences = preferences;

  static const String _usersKey = 'preserva_registered_users';
  static const String _sessionKey = 'preserva_active_session';
  static const String _legacyCurrentUserKey = 'preserva_current_user';
  static const String _rememberMeKey = 'preserva_remember_me';
  static const String _rememberedEmailKey = 'preserva_remembered_email';

  static const int _hashVersion = 2;
  static const int _defaultHashIterations = 12000;
  static const Duration _sessionLifetime = Duration(days: 30);

  SharedPreferences? _preferences;
  Future<void>? _initialization;
  bool _initialized = false;
  List<AuthUser> _users = <AuthUser>[];
  AuthUser? _currentUser;
  String? _activeSessionTokenHash;
  bool _rememberMe = true;
  String? _rememberedEmail;

  List<AuthUser> get users => List<AuthUser>.unmodifiable(_users);
  AuthUser? get currentUser => _currentUser;
  bool get rememberMe => _rememberMe;
  String? get rememberedEmail => _rememberedEmail;

  AuthStatus get status {
    if (!_initialized) {
      return AuthStatus.initializing;
    }
    return _currentUser == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;
  }

  bool get isInitializing => status == AuthStatus.initializing;
  bool get isAuthenticated => status == AuthStatus.authenticated;

  Future<void> initialize() {
    if (_initialized) {
      return Future<void>.value();
    }
    return _initialization ??= _load().whenComplete(() {
      _initialization = null;
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    await initialize();

    final String? nameError = Validation.name(name);
    if (nameError != null) {
      throw AuthException(nameError);
    }
    final String? emailError = Validation.email(email);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    final String? passwordError = Validation.password(password);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    final String normalizedEmail = email.trim().toLowerCase();
    final bool emailExists = _users.any(
      (AuthUser user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (emailExists) {
      throw const AuthException('Email already registered');
    }

    final String id = _createRandomHex(16);
    final String salt = _createRandomHex(32);
    final AuthUser user = AuthUser(
      id: id,
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      passwordHash: _derivePasswordHash(
        password,
        salt,
        iterations: _defaultHashIterations,
      ),
      salt: salt,
      hashIterations: _defaultHashIterations,
      hashVersion: _hashVersion,
    );

    _users.add(user);
    await _saveUsers();

    _rememberMe = rememberMe;
    await _preferences!.setBool(_rememberMeKey, rememberMe);
    if (rememberMe) {
      _rememberedEmail = normalizedEmail;
      await _preferences!.setString(_rememberedEmailKey, normalizedEmail);
    } else {
      _rememberedEmail = null;
      await _preferences!.remove(_rememberedEmailKey);
    }

    await _startSession(user, persistSession: rememberMe);
  }

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    await initialize();

    final String? emailError = Validation.email(email);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    final String? passwordError = Validation.password(password);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    final String normalizedEmail = email.trim().toLowerCase();
    final int matchedIndex = _users.indexWhere(
      (AuthUser user) => user.email.toLowerCase() == normalizedEmail,
    );

    if (matchedIndex == -1) {
      throw const AuthException(
        'No account found for this email. Check the address or create a new account.',
      );
    }

    AuthUser matchedUser = _users[matchedIndex];
    if (!_verifyPassword(password, matchedUser)) {
      throw const AuthException(
        'Incorrect password. Please try again or use Forgot password.',
      );
    }

    // Upgrade legacy v1 single-pass SHA-256 hashes seamlessly on successful login.
    if (matchedUser.hashVersion < _hashVersion ||
        matchedUser.hashIterations < _defaultHashIterations) {
      final String newSalt = _createRandomHex(32);
      matchedUser = AuthUser(
        id: matchedUser.id,
        name: matchedUser.name,
        email: matchedUser.email,
        region: matchedUser.region,
        bio: matchedUser.bio,
        createdAt: matchedUser.createdAt,
        passwordHash: _derivePasswordHash(
          password,
          newSalt,
          iterations: _defaultHashIterations,
        ),
        salt: newSalt,
        hashIterations: _defaultHashIterations,
        hashVersion: _hashVersion,
      );
      _users[matchedIndex] = matchedUser;
      await _saveUsers();
    }

    _rememberMe = rememberMe;
    await _preferences!.setBool(_rememberMeKey, rememberMe);
    if (rememberMe) {
      _rememberedEmail = normalizedEmail;
      await _preferences!.setString(_rememberedEmailKey, normalizedEmail);
    } else {
      _rememberedEmail = null;
      await _preferences!.remove(_rememberedEmailKey);
    }

    await _startSession(matchedUser, persistSession: rememberMe);
  }

  /// Verifies that [email] belongs to a registered local account before
  /// allowing password recovery.
  Future<String> requestPasswordReset(String email) async {
    await initialize();

    final String? emailError = Validation.email(email);
    if (emailError != null) {
      throw AuthException(emailError);
    }

    final String normalizedEmail = email.trim().toLowerCase();
    final bool exists = _users.any(
      (AuthUser user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (!exists) {
      throw const AuthException(
        'No account found for this email. Check the address or create a new account.',
      );
    }
    return normalizedEmail;
  }

  /// Updates the password for a registered local account using a fresh salt,
  /// stretched hash, and invalidates any active session for that account.
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    await initialize();

    final String? emailError = Validation.email(email);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    final String? passwordError = Validation.password(newPassword);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    final String normalizedEmail = email.trim().toLowerCase();
    final int userIndex = _users.indexWhere(
      (AuthUser user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (userIndex == -1) {
      throw const AuthException(
        'No account found for this email. Please check the address and try again.',
      );
    }

    final AuthUser existing = _users[userIndex];
    final String newSalt = _createRandomHex(32);
    _users[userIndex] = AuthUser(
      id: existing.id,
      name: existing.name,
      email: existing.email,
      region: existing.region,
      bio: existing.bio,
      createdAt: existing.createdAt,
      passwordHash: _derivePasswordHash(
        newPassword,
        newSalt,
        iterations: _defaultHashIterations,
      ),
      salt: newSalt,
      hashIterations: _defaultHashIterations,
      hashVersion: _hashVersion,
    );
    await _saveUsers();

    // Revoke any persisted session belonging to this user.
    await _revokeSessionForUser(existing.id);
    notifyListeners();
  }

  /// Updates the currently signed-in user's editable profile details.
  Future<void> updateProfile({
    required String name,
    String region = '',
    String bio = '',
  }) async {
    await initialize();

    final AuthUser? current = _currentUser;
    if (current == null) {
      throw const AuthException('You must be signed in to update your profile.');
    }

    final String? nameError = Validation.name(name);
    if (nameError != null) {
      throw AuthException(nameError);
    }

    final int userIndex =
        _users.indexWhere((AuthUser user) => user.id == current.id);
    if (userIndex == -1) {
      throw const AuthException('Account record not found.');
    }

    final AuthUser existing = _users[userIndex];
    final AuthUser updated = AuthUser(
      id: existing.id,
      name: name.trim(),
      email: existing.email,
      region: region.trim(),
      bio: bio.trim(),
      createdAt: existing.createdAt,
      passwordHash: existing.passwordHash,
      salt: existing.salt,
      hashIterations: existing.hashIterations,
      hashVersion: existing.hashVersion,
    );

    _users[userIndex] = updated;
    await _saveUsers();

    _currentUser = AuthUser(
      id: updated.id,
      name: updated.name,
      email: updated.email,
      region: updated.region,
      bio: updated.bio,
      createdAt: updated.createdAt,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    await initialize();
    try {
      await _preferences!.remove(_sessionKey);
      await _preferences!.remove(_legacyCurrentUserKey);
    } finally {
      _activeSessionTokenHash = null;
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> _load() async {
    final SharedPreferences preferences =
        _preferences ??= await SharedPreferences.getInstance();

    final String? usersJson = preferences.getString(_usersKey);
    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(usersJson);
        if (decoded is List<dynamic>) {
          _users = decoded
              .whereType<Map<String, dynamic>>()
              .map((Map<String, dynamic> item) => AuthUser.fromJson(item))
              .toList();
        }
      } on FormatException {
        _users = <AuthUser>[];
      }
    }

    _rememberMe = preferences.getBool(_rememberMeKey) ?? true;
    _rememberedEmail = preferences.getString(_rememberedEmailKey);

    await _restoreSession(preferences);

    _initialized = true;
    notifyListeners();
  }

  Future<void> _restoreSession(SharedPreferences preferences) async {
    // Always remove any legacy unsigned user object.
    await preferences.remove(_legacyCurrentUserKey);

    final String? sessionJson = preferences.getString(_sessionKey);
    if (sessionJson == null || sessionJson.isEmpty) {
      _currentUser = null;
      return;
    }

    try {
      final Object? decoded = jsonDecode(sessionJson);
      if (decoded is! Map<String, dynamic>) {
        await preferences.remove(_sessionKey);
        return;
      }

      final String userId = _readJsonString(decoded['userId']);
      final String token = _readJsonString(decoded['token']);
      final String tokenHash = _readJsonString(decoded['tokenHash']);
      final Object? rawExpiresAt = decoded['expiresAt'];

      if (userId.isEmpty ||
          token.isEmpty ||
          tokenHash.isEmpty ||
          rawExpiresAt is! int) {
        await preferences.remove(_sessionKey);
        return;
      }

      final DateTime expiresAt =
          DateTime.fromMillisecondsSinceEpoch(rawExpiresAt, isUtc: true);
      if (DateTime.now().toUtc().isAfter(expiresAt)) {
        await preferences.remove(_sessionKey);
        return;
      }

      final String expectedTokenHash = _hashSessionToken(token);
      if (!_constantTimeEquals(expectedTokenHash, tokenHash)) {
        await preferences.remove(_sessionKey);
        return;
      }

      final int userIndex =
          _users.indexWhere((AuthUser user) => user.id == userId);
      if (userIndex == -1) {
        await preferences.remove(_sessionKey);
        return;
      }

      final AuthUser matched = _users[userIndex];
      _activeSessionTokenHash = tokenHash;
      _currentUser = AuthUser(
        id: matched.id,
        name: matched.name,
        email: matched.email,
        region: matched.region,
        bio: matched.bio,
        createdAt: matched.createdAt,
      );
    } on FormatException {
      await preferences.remove(_sessionKey);
      _currentUser = null;
    }
  }

  Future<void> _saveUsers() async {
    final List<Map<String, dynamic>> encodedUsers = _users
        .map(
          (AuthUser user) => user.toJson(includeCredentials: true),
        )
        .toList();
    await _preferences!.setString(_usersKey, jsonEncode(encodedUsers));
  }

  Future<void> _startSession(
    AuthUser user, {
    bool persistSession = true,
  }) async {
    final AuthUser sessionUser = AuthUser(
      id: user.id,
      name: user.name,
      email: user.email,
      region: user.region,
      bio: user.bio,
      createdAt: user.createdAt,
    );

    final String token = _createRandomHex(32);
    final String tokenHash = _hashSessionToken(token);
    final int expiresAtMs =
        DateTime.now().toUtc().add(_sessionLifetime).millisecondsSinceEpoch;

    await _preferences!.remove(_legacyCurrentUserKey);
    if (persistSession) {
      final Map<String, dynamic> sessionRecord = <String, dynamic>{
        'userId': user.id,
        'token': token,
        'tokenHash': tokenHash,
        'expiresAt': expiresAtMs,
      };
      await _preferences!.setString(_sessionKey, jsonEncode(sessionRecord));
    } else {
      await _preferences!.remove(_sessionKey);
    }

    _activeSessionTokenHash = tokenHash;
    _currentUser = sessionUser;
    notifyListeners();
  }

  Future<void> _revokeSessionForUser(String userId) async {
    final String? sessionJson = _preferences!.getString(_sessionKey);
    if (sessionJson != null && sessionJson.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(sessionJson);
        if (decoded is Map<String, dynamic> &&
            _readJsonString(decoded['userId']) == userId) {
          await _preferences!.remove(_sessionKey);
        }
      } on FormatException {
        await _preferences!.remove(_sessionKey);
      }
    }

    if (_currentUser?.id == userId || _activeSessionTokenHash == null) {
      _activeSessionTokenHash = null;
      _currentUser = null;
    }
  }

  bool _verifyPassword(String password, AuthUser user) {
    if (user.salt.isEmpty || user.passwordHash.isEmpty) {
      return false;
    }
    if (user.hashVersion >= 2 && user.hashIterations > 0) {
      final String candidate = _derivePasswordHash(
        password,
        user.salt,
        iterations: user.hashIterations,
      );
      return _constantTimeEquals(candidate, user.passwordHash);
    }

    // Backwards-compatible verification for legacy v1 records.
    final String legacyHash =
        sha256.convert(utf8.encode('${user.salt}:$password')).toString();
    return _constantTimeEquals(legacyHash, user.passwordHash);
  }

  /// Stretched HMAC-SHA256 key derivation (never stores plain-text passwords).
  String _derivePasswordHash(
    String password,
    String salt, {
    required int iterations,
  }) {
    final List<int> saltBytes = utf8.encode(salt);
    final List<int> passwordBytes = utf8.encode(password);
    final Hmac hmac = Hmac(sha256, passwordBytes);

    List<int> block = hmac.convert(saltBytes).bytes;
    final List<int> result = List<int>.from(block);

    for (int i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (int j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }

    return result
        .map((int byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  String _hashSessionToken(String token) {
    return sha256.convert(utf8.encode('preserva-session:$token')).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  String _createRandomHex(int byteCount) {
    final Random random = Random.secure();
    return List<int>.generate(
      byteCount,
      (_) => random.nextInt(256),
    ).map((int byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}

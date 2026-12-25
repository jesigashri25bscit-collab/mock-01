import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:preserva/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AuthProvider', () {
    test('registers user without storing plain-text password', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      const String password = 'SecretHeritagePassword9!';
      await auth.register(
        name: '  Elena Rossi  ',
        email: '  Elena@Example.COM  ',
        password: password,
      );

      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentUser?.name, 'Elena Rossi');
      expect(auth.currentUser?.email, 'elena@example.com');

      final String rawUsers = prefs.getString('preserva_registered_users')!;
      expect(rawUsers.contains(password), isFalse);

      final List<dynamic> decoded = jsonDecode(rawUsers) as List<dynamic>;
      final Map<String, dynamic> stored =
          decoded.first as Map<String, dynamic>;
      expect(stored['hashVersion'], 2);
      expect((stored['salt'] as String).length, 64);
      expect((stored['passwordHash'] as String).length, 64);
      expect(stored['hashIterations'], greaterThanOrEqualTo(10000));
    });

    test('prevents duplicate email registration', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Marco',
        email: 'marco@example.com',
        password: 'password123',
      );

      expect(
        () => auth.register(
          name: 'Marco 2',
          email: 'MARCO@example.com',
          password: 'anotherpassword',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('authenticates valid credentials and rejects invalid ones', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Clara',
        email: 'clara@example.com',
        password: 'myPassword1',
      );
      await auth.logout();
      expect(auth.isAuthenticated, isFalse);

      await expectLater(
        auth.login(email: 'unknown@example.com', password: 'myPassword1'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        auth.login(email: 'clara@example.com', password: 'wrongPassword'),
        throwsA(isA<AuthException>()),
      );

      await auth.login(email: 'clara@example.com', password: 'myPassword1');
      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentUser?.email, 'clara@example.com');
    });

    test('restores valid session and rejects tampered/expired sessions',
        () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Sora',
        email: 'sora@example.com',
        password: 'safePassword2',
        rememberMe: true,
      );

      // Fresh instance should restore valid persisted session
      final AuthProvider restored = AuthProvider(preferences: prefs);
      await restored.initialize();
      expect(restored.isAuthenticated, isTrue);
      expect(restored.currentUser?.email, 'sora@example.com');

      // Tamper with session token hash -> should be rejected and cleared
      final Map<String, dynamic> session = jsonDecode(
        prefs.getString('preserva_active_session')!,
      ) as Map<String, dynamic>;
      session['tokenHash'] = 'deadbeef';
      await prefs.setString('preserva_active_session', jsonEncode(session));

      final AuthProvider tampered = AuthProvider(preferences: prefs);
      await tampered.initialize();
      expect(tampered.isAuthenticated, isFalse);
      expect(prefs.getString('preserva_active_session'), isNull);
    });

    test('rememberMe false does not persist session token', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Nadia',
        email: 'nadia@example.com',
        password: 'password123',
        rememberMe: false,
      );
      expect(auth.isAuthenticated, isTrue);
      expect(prefs.getString('preserva_active_session'), isNull);

      final AuthProvider restarted = AuthProvider(preferences: prefs);
      await restarted.initialize();
      expect(restarted.isAuthenticated, isFalse);
    });

    test('recovers password and revokes active session', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Tomas',
        email: 'tomas@example.com',
        password: 'oldPassword1',
      );
      expect(auth.isAuthenticated, isTrue);

      await expectLater(
        auth.requestPasswordReset('missing@example.com'),
        throwsA(isA<AuthException>()),
      );

      final String verified =
          await auth.requestPasswordReset('TOMAS@example.com');
      expect(verified, 'tomas@example.com');

      await auth.resetPassword(
        email: verified,
        newPassword: 'newPassword2!',
      );
      expect(auth.isAuthenticated, isFalse);
      expect(prefs.getString('preserva_active_session'), isNull);

      await expectLater(
        auth.login(email: 'tomas@example.com', password: 'oldPassword1'),
        throwsA(isA<AuthException>()),
      );

      await auth.login(email: 'tomas@example.com', password: 'newPassword2!');
      expect(auth.isAuthenticated, isTrue);
    });

    test('updates and persists editable profile details', () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Ananya',
        email: 'ananya@example.com',
        password: 'password123',
      );
      expect(auth.currentUser?.createdAt, isNotEmpty);

      await auth.updateProfile(
        name: '  Ananya Iyer  ',
        region: 'Tamil Nadu',
        bio: 'Keeping summer vathal and mango thokku alive.',
      );
      expect(auth.currentUser?.name, 'Ananya Iyer');
      expect(auth.currentUser?.region, 'Tamil Nadu');
      expect(
        auth.currentUser?.bio,
        'Keeping summer vathal and mango thokku alive.',
      );

      final AuthProvider restarted = AuthProvider(preferences: prefs);
      await restarted.initialize();
      expect(restarted.currentUser?.name, 'Ananya Iyer');
      expect(restarted.currentUser?.region, 'Tamil Nadu');
      expect(
        restarted.currentUser?.bio,
        'Keeping summer vathal and mango thokku alive.',
      );
    });

    test('logout securely clears active session and prevents auto-login',
        () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);

      await auth.register(
        name: 'Vikram',
        email: 'vikram@example.com',
        password: 'password123',
        rememberMe: true,
      );
      expect(auth.isAuthenticated, isTrue);
      expect(prefs.getString('preserva_active_session'), isNotNull);

      await auth.logout();
      expect(auth.isAuthenticated, isFalse);
      expect(auth.currentUser, isNull);
      expect(prefs.getString('preserva_active_session'), isNull);
      expect(prefs.getString('preserva_current_user'), isNull);

      final AuthProvider reopened = AuthProvider(preferences: prefs);
      await reopened.initialize();
      expect(reopened.isAuthenticated, isFalse);
      expect(reopened.currentUser, isNull);
    });
  });
}

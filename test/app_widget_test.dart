import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:preserva/data/heritage_stories.dart';
import 'package:preserva/data/preservation_entries.dart';
import 'package:preserva/data/regional_traditions.dart';
import 'package:preserva/main.dart';
import 'package:preserva/providers/auth_provider.dart';
import 'package:preserva/providers/entries_provider.dart';
import 'package:preserva/screens/add_entry_screen.dart';
import 'package:preserva/screens/entry_detail_screen.dart';
import 'package:preserva/screens/explore_screen.dart';
import 'package:preserva/screens/favorites_screen.dart';
import 'package:preserva/screens/forgot_password_screen.dart';
import 'package:preserva/screens/heritage_story_detail_screen.dart';
import 'package:preserva/screens/login_screen.dart';
import 'package:preserva/screens/main_shell_screen.dart';
import 'package:preserva/screens/preservation_guide_screen.dart';
import 'package:preserva/screens/profile_screen.dart';
import 'package:preserva/screens/region_detail_screen.dart';
import 'package:preserva/screens/register_screen.dart';
import 'package:preserva/screens/settings_screen.dart';
import 'package:preserva/screens/welcome_screen.dart';
import 'package:preserva/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithProviders({
  required AuthProvider auth,
  required EntriesProvider entries,
  required Widget child,
  Map<String, WidgetBuilder>? routes,
}) {
  return MultiProvider(
    providers: <SingleChildWidget>[
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<EntriesProvider>.value(value: entries),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
      routes: routes ??
          <String, WidgetBuilder>{
            WelcomeScreen.routeName: (_) => const WelcomeScreen(),
            LoginScreen.routeName: (_) => const LoginScreen(),
            RegisterScreen.routeName: (_) => const RegisterScreen(),
            ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
            MainShellScreen.routeName: (_) => const MainShellScreen(),
            ExploreScreen.routeName: (_) => const ExploreScreen(),
            FavoritesScreen.routeName: (_) => const FavoritesScreen(),
            ProfileScreen.routeName: (_) => const ProfileScreen(),
            SettingsScreen.routeName: (_) => const SettingsScreen(),
            AddEntryScreen.routeName: (_) => const AddEntryScreen(),
          },
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == EntryDetailScreen.routeName &&
            settings.arguments is EntryDetailArguments) {
          final EntryDetailArguments args =
              settings.arguments! as EntryDetailArguments;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => EntryDetailScreen(
              entry: args.entry,
              isFavorite: args.isFavorite,
            ),
          );
        }
        return null;
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Multi-screen-size rendering & overflow checks', () {
    const List<Size> screenSizes = <Size>[
      Size(360, 640), // Small Android phone
      Size(390, 844), // Standard modern phone
      Size(800, 1024), // Tablet portrait
    ];

    for (final Size size in screenSizes) {
      testWidgets('renders key screens without overflow at ${size.width.toInt()}x${size.height.toInt()}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final AuthProvider auth = AuthProvider(preferences: prefs);
        await auth.initialize();
        final EntriesProvider entries = EntriesProvider(preferences: prefs);

        // Welcome Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const WelcomeScreen(),
          ),
        );
        await tester.pump();
        expect(find.text('GET STARTED'), findsOneWidget);
        expect(find.text('ALREADY HAVE AN ACCOUNT'), findsOneWidget);

        // Login Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const LoginScreen(),
          ),
        );
        await tester.pump();
        expect(find.text('SIGN IN'), findsOneWidget);

        // Register Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const RegisterScreen(),
          ),
        );
        await tester.pump();
        expect(find.text('SIGN UP'), findsOneWidget);

        // Forgot Password Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const ForgotPasswordScreen(),
          ),
        );
        await tester.pump();
        expect(find.text('REQUEST RESET'), findsOneWidget);

        // Authenticated shell (Home, Explore, Favourites, Profile)
        await auth.register(
          name: 'Kavya Devi',
          email: 'kavya@example.com',
          password: 'Password1!',
        );
        await entries.syncUser(auth.currentUser!.id);

        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const MainShellScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Explore'), findsOneWidget);
        expect(find.text('Favourites'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);

        // Switch through every tab
        await tester.tap(find.text('Explore'));
        await tester.pumpAndSettle();
        expect(find.text('Explore Heritage Traditions'), findsOneWidget);

        await tester.tap(find.text('Favourites'));
        await tester.pumpAndSettle();
        expect(find.text('Saved Ledger'), findsOneWidget);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Kavya Devi'), findsWidgets);

        // Settings Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: const SettingsScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Settings'), findsOneWidget);

        // Entry Detail Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: EntryDetailScreen(entry: preservationEntries.first),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(preservationEntries.first.title), findsOneWidget);

        // Preservation Guide Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: PreservationGuideScreen(entry: preservationEntries.first),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Step-by-Step Guide'), findsOneWidget);

        // Heritage Story Detail Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: HeritageStoryDetailScreen(story: kHeritageStories.first),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(kHeritageStories.first.title), findsOneWidget);

        // Region Detail Screen
        await tester.pumpWidget(
          _wrapWithProviders(
            auth: auth,
            entries: entries,
            child: RegionDetailScreen(region: kIndianRegions.first),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(kIndianRegions.first.name), findsOneWidget);
      });
    }
  });

  group('End-to-end interactive flows', () {
    testWidgets('Welcome navigation buttons open Register and Login',
        (WidgetTester tester) async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);
      await auth.initialize();
      final EntriesProvider entries = EntriesProvider(preferences: prefs);

      await tester.pumpWidget(
        _wrapWithProviders(
          auth: auth,
          entries: entries,
          child: const WelcomeScreen(),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('GET STARTED'));
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('ALREADY HAVE AN ACCOUNT'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('Register -> Logout confirmation -> Login flow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);
      await auth.initialize();
      final EntriesProvider entries = EntriesProvider(preferences: prefs);

      await tester.pumpWidget(
        _wrapWithProviders(
          auth: auth,
          entries: entries,
          child: const RegisterScreen(),
        ),
      );
      await tester.pump();

      // Empty submit triggers validation errors
      await tester.tap(find.text('SIGN UP'));
      await tester.pump();
      expect(find.text('Full name is required'), findsOneWidget);

      // Fill valid registration form
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Priya Sharma',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'priya@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'SecurePass9!',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'SecurePass9!',
      );

      await tester.tap(find.text('SIGN UP'));
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isTrue);
      await entries.syncUser(auth.currentUser!.id);
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);

      // Let the welcome SnackBar dismiss so it doesn't sit over SIGN OUT
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Open Profile & trigger Logout confirmation
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      // Drag Profile ListView to bottom so SIGN OUT is clearly visible
      final Finder profileList = find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(ListView),
      );
      await tester.drag(profileList, const Offset(0, -1500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SIGN OUT'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);

      // Confirm sign out
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isFalse);
      expect(find.text('GET STARTED'), findsOneWidget);
    });

    testWidgets('Explore search, friendly empty state, and favourites toggle',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AuthProvider auth = AuthProvider(preferences: prefs);
      await auth.register(
        name: 'Arjun',
        email: 'arjun@example.com',
        password: 'Password1!',
      );
      final EntriesProvider entries = EntriesProvider(preferences: prefs);
      await entries.syncUser(auth.currentUser!.id);

      await tester.pumpWidget(
        _wrapWithProviders(
          auth: auth,
          entries: entries,
          child: const ExploreScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Search for a non-existent item -> friendly empty state
      await tester.enterText(find.byType(TextFormField), 'zzzz-no-match');
      await tester.pumpAndSettle();
      expect(
        find.text('No traditions found for "zzzz-no-match"'),
        findsOneWidget,
      );

      // Scroll down to Clear Filters and tap it
      await tester.ensureVisible(find.text('Clear Filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();
      expect(find.text('Lacto-Fermentation'), findsOneWidget);

      // Toggle favourite on first card
      final Finder firstBookmark = find.byTooltip('Bookmark entry').first;
      await tester.tap(firstBookmark);
      await tester.pumpAndSettle();
      expect(entries.favorites, hasLength(1));
    });

    testWidgets('PreservaApp boots cleanly with AuthGate/SplashScreen',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: <SingleChildWidget>[
            ChangeNotifierProvider<AuthProvider>(
              create: (_) => AuthProvider()..initialize(),
            ),
            ChangeNotifierProxyProvider<AuthProvider, EntriesProvider>(
              create: (_) => EntriesProvider(),
              update: (_, AuthProvider auth, EntriesProvider? entries) =>
                  (entries ?? EntriesProvider())..syncUser(auth.currentUser?.id),
            ),
          ],
          child: const PreservaApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();
      expect(find.text('GET STARTED'), findsOneWidget);
    });
  });
}

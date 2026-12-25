import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'providers/auth_provider.dart';
import 'providers/entries_provider.dart';
import 'screens/add_entry_screen.dart';
import 'screens/entry_detail_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initialize(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, EntriesProvider>(
          create: (_) => EntriesProvider(),
          update: (_, AuthProvider auth, EntriesProvider? entries) {
            return (entries ?? EntriesProvider())
              ..syncUser(auth.currentUser?.id);
          },
        ),
      ],
      child: const PreservaApp(),
    ),
  );
}

class PreservaApp extends StatelessWidget {
  const PreservaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Preserva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      routes: <String, WidgetBuilder>{
        SplashScreen.routeName: (_) => const SplashScreen(),
        WelcomeScreen.routeName: (_) => const WelcomeScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        MainShellScreen.routeName: (_) =>
            const _ProtectedRoute(child: MainShellScreen()),
        HomeDashboardScreen.routeName: (_) =>
            const _ProtectedRoute(child: HomeDashboardScreen()),
        ExploreScreen.routeName: (_) =>
            const _ProtectedRoute(child: ExploreScreen()),
        FavoritesScreen.routeName: (_) =>
            const _ProtectedRoute(child: FavoritesScreen()),
        ProfileScreen.routeName: (_) =>
            const _ProtectedRoute(child: ProfileScreen()),
        SettingsScreen.routeName: (_) =>
            const _ProtectedRoute(child: SettingsScreen()),
        AddEntryScreen.routeName: (_) =>
            const _ProtectedRoute(child: AddEntryScreen()),
      },
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == EntryDetailScreen.routeName &&
            settings.arguments is EntryDetailArguments) {
          final EntryDetailArguments args =
              settings.arguments! as EntryDetailArguments;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => _ProtectedRoute(
              child: EntryDetailScreen(
                entry: args.entry,
                isFavorite: args.isFavorite,
              ),
            ),
          );
        }
        return null;
      },
    );
  }
}

/// Prevents unauthenticated access to protected screens (including after logout).
class _ProtectedRoute extends StatelessWidget {
  const _ProtectedRoute({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AuthStatus status = context.watch<AuthProvider>().status;

    switch (status) {
      case AuthStatus.initializing:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case AuthStatus.authenticated:
        return child;
      case AuthStatus.unauthenticated:
        return const WelcomeScreen();
    }
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthStatus status = context.watch<AuthProvider>().status;

    switch (status) {
      case AuthStatus.initializing:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case AuthStatus.authenticated:
        return const MainShellScreen();
      case AuthStatus.unauthenticated:
        return const WelcomeScreen();
    }
  }
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_dashboard_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  static const String routeName = '/home';

  const MainShellScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;
  String _exploreMethod = 'All';
  String _exploreQuery = '';
  int _exploreKeySeed = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
  }

  void _selectTab(int index) {
    if (_currentIndex == index) {
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  void _openExploreWithFilter({String method = 'All', String query = ''}) {
    setState(() {
      _exploreMethod = method;
      _exploreQuery = query;
      _exploreKeySeed += 1;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color barBackground =
        isDark ? AppColors.forestGreenDeep : AppColors.cardLight;
    final Color selectedColor =
        isDark ? AppColors.antiqueGold : AppColors.forestGreen;
    final Color unselectedColor =
        isDark ? AppColors.inkMutedOnDark : AppColors.inkMuted;
    final Color indicatorColor = isDark
        ? AppColors.antiqueGold.withValues(alpha: 0.2)
        : AppColors.cream;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          HomeDashboardScreen(
            onOpenExplore: _openExploreWithFilter,
            onOpenFavorites: () => _selectTab(2),
          ),
          ExploreScreen(
            key: ValueKey<String>(
              'explore-$_exploreKeySeed-$_exploreMethod-$_exploreQuery',
            ),
            initialMethod: _exploreMethod,
            initialQuery: _exploreQuery,
          ),
          const FavoritesScreen(),
          ProfileScreen(
            onOpenExplore: () => _selectTab(1),
            onOpenFavorites: () => _selectTab(2),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: barBackground,
          border: Border(
            top: BorderSide(
              color: AppColors.antiqueGold.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.forestGreenDeep.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: barBackground,
            indicatorColor: indicatorColor,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(
                color: selectedColor.withValues(alpha: 0.25),
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) {
                final bool isSelected = states.contains(WidgetState.selected);
                return AppTextStyles.labelSmall.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 0.6,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? selectedColor : unselectedColor,
                );
              },
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) {
                final bool isSelected = states.contains(WidgetState.selected);
                return IconThemeData(
                  size: 22,
                  color: isSelected ? selectedColor : unselectedColor,
                );
              },
            ),
          ),
          child: NavigationBar(
            height: 68,
            selectedIndex: _currentIndex,
            onDestinationSelected: _selectTab,
            animationDuration: const Duration(milliseconds: 260),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favourites',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

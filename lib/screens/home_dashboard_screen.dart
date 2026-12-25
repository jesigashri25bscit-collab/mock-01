import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/heritage_stories.dart';
import '../data/regional_traditions.dart';
import '../models/preservation_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import '../widgets/entry_card.dart';
import '../widgets/food_category_card.dart';
import '../widgets/method_badge.dart';
import '../widgets/preserva_brand.dart';
import 'add_entry_screen.dart';
import 'entry_detail_screen.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'heritage_story_detail_screen.dart';
import 'region_detail_screen.dart';
import 'welcome_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  static const String routeName = '/home-dashboard';

  const HomeDashboardScreen({
    super.key,
    this.onOpenExplore,
    this.onOpenFavorites,
  });

  final void Function({String method, String query})? onOpenExplore;
  final VoidCallback? onOpenFavorites;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greetingText(String? fullName) {
    final int hour = DateTime.now().hour;
    final String salutation = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final String trimmed = (fullName ?? '').trim();
    if (trimmed.isEmpty) {
      return salutation;
    }
    final String firstName = trimmed.split(RegExp(r'\s+')).first;
    return '$salutation, $firstName';
  }

  void _openExplore({String method = 'All', String query = ''}) {
    if (widget.onOpenExplore != null) {
      widget.onOpenExplore!(method: method, query: query);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExploreScreen(
          initialMethod: method,
          initialQuery: query,
        ),
      ),
    );
  }

  void _openFavorites() {
    if (widget.onOpenFavorites != null) {
      widget.onOpenFavorites!();
      return;
    }
    Navigator.of(context).pushNamed(FavoritesScreen.routeName);
  }

  void _openAddEntry() {
    Navigator.of(context).pushNamed(AddEntryScreen.routeName);
  }

  void _openDetail(PreservationEntry entry) {
    final EntriesProvider entries = context.read<EntriesProvider>();
    Navigator.of(context).pushNamed(
      EntryDetailScreen.routeName,
      arguments: EntryDetailArguments(
        entry: entry,
        isFavorite: entries.isFavorite(entry.id),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text('Are you sure you want to leave Preserva?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await context.read<AuthProvider>().logout();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      WelcomeScreen.routeName,
      (Route<dynamic> route) => false,
    );
  }

  Widget _sectionHeader(
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return Row(
      children: <Widget>[
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.terracotta,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
      ],
    );
  }

  Widget _buildFeaturedCard(
    PreservationEntry entry,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return GestureDetector(
      onTap: () => _openDetail(entry),
      child: Container(
        height: 215,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.forestGreenDeep.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              'assets/images/featured_fermentation.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: AppColors.forestGreen,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.0, 0.45, 1.0],
                  colors: <Color>[
                    Color(0x330F2820),
                    Color(0x660F2820),
                    Color(0xE60F2820),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.antiqueGold,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          'FEATURED HERITAGE',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.forestGreenDeep,
                            fontSize: 9.5,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      MethodBadge(method: entry.method),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppColors.warmIvory,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${entry.region} · ${entry.era}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Text(
                            'Explore guide',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.antiqueGold,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: AppColors.antiqueGold,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularMethods(
    List<PreservationEntry> allEntries,
    ThemeData theme,
  ) {
    final Map<String, List<PreservationEntry>> grouped =
        groupByMethod(allEntries);

    final List<_MethodShowcase> methods = <_MethodShowcase>[
      const _MethodShowcase(
        method: 'Fermenting',
        subtitle: 'Brine & wild cultures',
        imageAsset: 'assets/images/featured_fermentation.jpg',
      ),
      const _MethodShowcase(
        method: 'Drying',
        subtitle: 'Sun, air & herbs',
        imageAsset: 'assets/images/method_drying.jpg',
      ),
      const _MethodShowcase(
        method: 'Pickling',
        subtitle: 'Vinegar & spice craft',
        imageAsset: 'assets/images/method_pickling.jpg',
      ),
      const _MethodShowcase(
        method: 'Smoking',
        subtitle: 'Hardwood aroma',
        imageAsset: 'assets/images/method_smoking.jpg',
      ),
    ];

    return SizedBox(
      height: 176,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: methods.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          final _MethodShowcase item = methods[index];
          final int count = grouped[item.method]?.length ?? 0;
          final Color accent = getMethodColor(item.method);

          return GestureDetector(
            onTap: () => _openExplore(method: item.method),
            child: Container(
              width: 152,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.antiqueGold.withValues(alpha: 0.45),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    item.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => ColoredBox(color: accent),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: <double>[0.0, 0.45, 1.0],
                        colors: <Color>[
                          Color(0x220F2820),
                          Color(0x770F2820),
                          Color(0xEB0F2820),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.forestGreen.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: AppColors.antiqueGold.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        '$count',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.antiqueGold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 24,
                          height: 3,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.method,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.warmIvory,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRegionalDiscovery(ThemeData theme) {
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kIndianRegions.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          final IndianRegion region = kIndianRegions[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RegionDetailScreen(region: region),
                ),
              );
            },
            child: Container(
              width: 212,
              decoration: BoxDecoration(
                color: AppColors.forestGreen,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.antiqueGold.withValues(alpha: 0.5),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    region.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => ColoredBox(
                      color: region.accentColor,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: <double>[0.0, 0.42, 1.0],
                        colors: <Color>[
                          Color(0x280F2820),
                          Color(0x700F2820),
                          Color(0xF00F2820),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.forestGreenDeep
                                  .withValues(alpha: 0.85),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: AppColors.antiqueGold
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                            child: Text(
                              '${region.signatureFoods.length} SPECIALTIES',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.antiqueGold,
                                fontSize: 8.5,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 24,
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: region.accentColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              region.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily: AppTextStyles.displayFontFamily,
                                fontFamilyFallback:
                                    AppTextStyles.displayFontFallback,
                                color: AppColors.warmIvory,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              region.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.cream.withValues(alpha: 0.88),
                                fontSize: 11,
                                height: 1.32,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeritageStories(ThemeData theme) {
    return SizedBox(
      height: 224,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kHeritageStories.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          final HeritageStory story = kHeritageStories[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HeritageStoryDetailScreen(story: story),
                ),
              );
            },
            child: Container(
              width: 248,
              decoration: BoxDecoration(
                color: AppColors.forestGreen,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: AppColors.antiqueGold.withValues(alpha: 0.55),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    story.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: <double>[0.0, 0.38, 1.0],
                        colors: <Color>[
                          Color(0x330F2820),
                          Color(0x770F2820),
                          Color(0xF20F2820),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.forestGreenDeep
                                    .withValues(alpha: 0.85),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                border: Border.all(
                                  color: AppColors.antiqueGold
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: Text(
                                story.readTime.toUpperCase(),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.antiqueGold,
                                  fontSize: 9,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            MethodBadge(method: story.methodTag),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              story.region.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.antiqueGold,
                                fontSize: 9,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              story.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily: AppTextStyles.displayFontFamily,
                                fontFamilyFallback:
                                    AppTextStyles.displayFontFallback,
                                color: AppColors.warmIvory,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              story.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.cream.withValues(alpha: 0.88),
                                fontSize: 11,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoodCategories(
    ThemeData theme,
    ColorScheme colors,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kPreservaFoodCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.08,
      ),
      itemBuilder: (BuildContext context, int index) {
        final FoodCategoryItem category = kPreservaFoodCategories[index];
        return FoodCategoryCard(
          category: category,
          onTap: () => _openExplore(
            method: category.method,
            query: category.query,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AuthUser? user = context.watch<AuthProvider>().currentUser;
    final EntriesProvider entriesProvider = context.watch<EntriesProvider>();

    if (entriesProvider.isSyncing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<PreservationEntry> allEntries = entriesProvider.entries;
    final PreservationEntry? featuredEntry = allEntries.isEmpty
        ? null
        : allEntries.firstWhere(
            (PreservationEntry e) => e.id == 'lacto-fermentation',
            orElse: () => allEntries.first,
          );

    // Custom entries first, then newest catalog entries
    final List<PreservationEntry> customEntries = allEntries
        .where((PreservationEntry e) => entriesProvider.isCustomEntry(e.id))
        .toList()
        .reversed
        .toList();
    final List<PreservationEntry> seededEntries = allEntries
        .where((PreservationEntry e) => !entriesProvider.isCustomEntry(e.id))
        .toList()
        .reversed
        .toList();
    final List<PreservationEntry> recentEntries = <PreservationEntry>[
      ...customEntries,
      ...seededEntries,
    ].take(4).toList();

    final List<PreservationEntry> searchResults = _searchQuery.trim().isEmpty
        ? const <PreservationEntry>[]
        : filterEntries(allEntries, query: _searchQuery);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home_record_fab',
        tooltip: 'Record entry',
        onPressed: _openAddEntry,
        icon: const Icon(Icons.add),
        label: const Text('RECORD'),
      ),
      body: Column(
        children: <Widget>[
          // Branded Forest Green Header with Greeting & Search
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.forestGreen,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.antiqueGold,
                  width: 1.4,
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: PreservaLogo(
                            emblemSize: 40,
                            fontSize: 18,
                            horizontal: true,
                            inverted: true,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Saved Ledger',
                          icon: const Icon(
                            Icons.bookmarks_outlined,
                            color: AppColors.antiqueGold,
                          ),
                          onPressed: _openFavorites,
                        ),
                        IconButton(
                          tooltip: 'Logout',
                          icon: const Icon(
                            Icons.logout_outlined,
                            color: AppColors.cream,
                          ),
                          onPressed: _confirmLogout,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _greetingText(user?.name),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.warmIvory,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'What heritage method will you preserve today?',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        style: const TextStyle(color: AppColors.forestGreenDeep),
                        onChanged: (String value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        onSubmitted: (String value) {
                          if (value.trim().isNotEmpty) {
                            _openExplore(query: value.trim());
                          }
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.warmIvory,
                          hintText: 'Search methods, regions, or ingredients...',
                          hintStyle: const TextStyle(
                            color: AppColors.inkMuted,
                            fontSize: 13.5,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.forestGreen,
                            size: 20,
                          ),
                          suffixIcon: _searchQuery.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close,
                                    color: AppColors.inkMuted,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(
                              color: AppColors.antiqueGold,
                              width: 1.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable Dashboard Body
          Expanded(
            child: RefreshIndicator(
              onRefresh: entriesProvider.refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xxxl + AppSpacing.xl,
                ),
                children: <Widget>[
                  if (_searchQuery.trim().isNotEmpty) ...<Widget>[
                    _sectionHeader(
                      'Search Results (${searchResults.length})',
                      actionLabel: 'Open Archive',
                      onAction: () => _openExplore(query: _searchQuery.trim()),
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (searchResults.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.antiqueGold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            const PreservaEmblem(size: 64),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'No matches for "$_searchQuery"',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Try searching by food name, ingredient (like "salt" or "vinegar"), region, or method.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              alignment: WrapAlignment.center,
                              children: const <String>[
                                'salt',
                                'vinegar',
                                'Fermenting',
                                'Europe',
                              ]
                                  .map(
                                    (String term) => ActionChip(
                                      label: Text(term),
                                      onPressed: () {
                                        _searchController.text = term;
                                        setState(() {
                                          _searchQuery = term;
                                        });
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Clear Search'),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final PreservationEntry entry in searchResults)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              EntryCard(
                                key: ValueKey<String>(
                                  'dash-search-${entry.id}',
                                ),
                                entry: entry,
                                showImage: true,
                                showSummary: true,
                                onTap: () => _openDetail(entry),
                              ),
                              if (getMatchLabels(entry, _searchQuery)
                                  .isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4,
                                    left: 4,
                                  ),
                                  child: Text(
                                    'Matched: ${getMatchLabels(entry, _searchQuery).join(' · ')}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.terracotta,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                  ] else ...<Widget>[
                    if (featuredEntry != null) ...<Widget>[
                      _buildFeaturedCard(featuredEntry, theme, colors),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                    _sectionHeader(
                      'Popular Preservation Methods',
                      actionLabel: 'See all',
                      onAction: () => _openExplore(),
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildPopularMethods(allEntries, theme),
                    const SizedBox(height: AppSpacing.xl),
                    _sectionHeader(
                      'Food Categories',
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildFoodCategories(theme, colors),
                    const SizedBox(height: AppSpacing.xl),
                    _sectionHeader(
                      'Heritage Stories',
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildHeritageStories(theme),
                    const SizedBox(height: AppSpacing.xl),
                    _sectionHeader(
                      'Regional Discovery · India',
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildRegionalDiscovery(theme),
                    const SizedBox(height: AppSpacing.xl),
                    _sectionHeader(
                      'Recently Added Entries',
                      actionLabel: 'View archive',
                      onAction: () => _openExplore(),
                      theme: theme,
                      colors: colors,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final PreservationEntry entry in recentEntries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: EntryCard(
                          key: ValueKey<String>('dash-recent-${entry.id}'),
                          entry: entry,
                          onTap: () => _openDetail(entry),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodShowcase {
  const _MethodShowcase({
    required this.method,
    required this.subtitle,
    required this.imageAsset,
  });

  final String method;
  final String subtitle;
  final String imageAsset;
}

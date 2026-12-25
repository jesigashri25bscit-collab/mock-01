import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import '../widgets/entry_card.dart';
import '../widgets/preserva_brand.dart';
import 'entry_detail_screen.dart';
import 'explore_screen.dart';

class FavoritesScreen extends StatefulWidget {
  static const String routeName = '/favorites';

  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const Duration _animationDuration = Duration(milliseconds: 220);

  String? _selectedMethod;

  Widget _summaryCard(
    String label,
    int count,
    IconData icon,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.terracotta),
            const SizedBox(height: AppSpacing.xs),
            AnimatedSwitcher(
              duration: _animationDuration,
              child: Text(
                '$count',
                key: ValueKey<int>(count),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 9.5,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(
    String title,
    String message,
    String actionLabel,
    IconData actionIcon,
    VoidCallback onAction,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PreservaLogo(
              emblemSize: 88,
              fontSize: 20,
              inverted: theme.brightness == Brightness.dark,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final EntriesProvider entries = context.watch<EntriesProvider>();
    if (entries.isSyncing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<PreservationEntry> favorites = filterEntries(
      entries.entries,
      favoritesOnly: true,
      favoriteIds: entries.favoriteIds,
    );
    final List<String> availableMethods = favorites
        .map((PreservationEntry entry) => entry.method)
        .toSet()
        .toList()
      ..sort();
    final String? selectedMethod = _selectedMethod != null &&
            availableMethods.contains(_selectedMethod)
        ? _selectedMethod
        : null;
    final List<PreservationEntry> visibleFavorites = selectedMethod == null
        ? favorites
        : favorites
            .where(
              (PreservationEntry entry) => entry.method == selectedMethod,
            )
            .toList();
    final int customNotes = favorites
        .where((PreservationEntry entry) => entries.isCustomEntry(entry.id))
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Ledger')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  _summaryCard(
                    'Total Saved',
                    favorites.length,
                    Icons.bookmark,
                    theme,
                    colors,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _summaryCard(
                    'Methods Explored',
                    availableMethods.length,
                    Icons.category_outlined,
                    theme,
                    colors,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _summaryCard(
                    'Custom Notes',
                    customNotes,
                    Icons.note_outlined,
                    theme,
                    colors,
                  ),
                ],
              ),
            ),
            if (favorites.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Filter by method',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: availableMethods.length,
                        itemBuilder: (BuildContext context, int index) {
                          final String method = availableMethods[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(method),
                              selected: selectedMethod == method,
                              onSelected: (_) {
                                setState(() {
                                  _selectedMethod =
                                      _selectedMethod == method ? null : method;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: AnimatedSize(
                duration: _animationDuration,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: _animationDuration,
                  child: visibleFavorites.isEmpty
                      ? _emptyState(
                          favorites.isEmpty
                              ? 'No saved guides yet'
                              : 'No saved guides for this method',
                          favorites.isEmpty
                              ? 'Save a guide to keep it here for quick access.'
                              : 'Tap the selected method again to clear the filter.',
                          favorites.isEmpty ? 'Browse Guide' : 'Clear Filter',
                          favorites.isEmpty
                              ? Icons.book_outlined
                              : Icons.filter_alt_off_outlined,
                          favorites.isEmpty
                              ? () => Navigator.of(context).pushReplacementNamed(
                                    ExploreScreen.routeName,
                                  )
                              : () => setState(() => _selectedMethod = null),
                          theme,
                          colors,
                        )
                      : RefreshIndicator(
                          key: ValueKey<String>(
                            'favorites-${visibleFavorites.length}-$selectedMethod',
                          ),
                          onRefresh: entries.refresh,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.xl,
                              AppSpacing.xs,
                              AppSpacing.xl,
                              AppSpacing.xxl,
                            ),
                            itemCount: visibleFavorites.length,
                            itemBuilder: (BuildContext context, int index) {
                              final PreservationEntry entry =
                                  visibleFavorites[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: EntryCard(
                                  key: ValueKey<String>(entry.id),
                                  entry: entry,
                                  onTap: () {
                                    Navigator.of(context).pushNamed(
                                      EntryDetailScreen.routeName,
                                      arguments: EntryDetailArguments(
                                        entry: entry,
                                        isFavorite: true,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

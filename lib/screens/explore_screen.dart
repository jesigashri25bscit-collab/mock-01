import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import '../widgets/app_text_field.dart';
import '../widgets/entry_card.dart';
import '../widgets/preserva_brand.dart';
import 'add_entry_screen.dart';
import 'entry_detail_screen.dart';

enum _ExploreView { list, byMethod }

class ExploreScreen extends StatefulWidget {
  static const String routeName = '/explore';

  const ExploreScreen({
    super.key,
    this.initialMethod = 'All',
    this.initialQuery = '',
  });

  final String initialMethod;
  final String initialQuery;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const Duration _animationDuration = Duration(milliseconds: 220);

  late final TextEditingController _searchController;
  late String _searchQuery;
  late String _selectedMethod;
  _ExploreView _view = _ExploreView.list;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery;
    _selectedMethod = widget.initialMethod;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddEntry() {
    return Navigator.of(context).pushNamed(AddEntryScreen.routeName);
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

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedMethod = 'All';
    });
  }

  List<PreservationEntry> _filterEntries(List<PreservationEntry> entries) {
    return filterEntries(
      entries,
      query: _searchQuery,
      method: _selectedMethod,
    );
  }

  static const List<String> _searchSuggestions = <String>[
    'salt',
    'vinegar',
    'Fermenting',
    'Mediterranean',
    'fruit',
  ];

  Widget _emptyState(
    ThemeData theme,
    ColorScheme colors,
    VoidCallback onClearFilters,
  ) {
    final String queryLabel = _searchQuery.trim();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const PreservaEmblem(size: 72),
            const SizedBox(height: AppSpacing.lg),
            Text(
              queryLabel.isEmpty
                  ? 'No traditions match this category'
                  : 'No traditions found for "$queryLabel"',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Try searching by food name, ingredient, region, or preservation method.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              alignment: WrapAlignment.center,
              children: _searchSuggestions
                  .map(
                    (String suggestion) => ActionChip(
                      label: Text(suggestion),
                      onPressed: () {
                        _searchController.text = suggestion;
                        setState(() {
                          _selectedMethod = 'All';
                          _searchQuery = suggestion;
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodHeader(
    String method,
    int count,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final Color methodColor = getMethodColor(method);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: AppColors.antiqueGold.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: methodColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              method.toUpperCase(),
              style: AppTextStyles.labelMedium.copyWith(
                color: colors.onSurface,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: methodColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.labelSmall.copyWith(
                color: ThemeData.estimateBrightnessForColor(methodColor) ==
                        Brightness.dark
                    ? AppColors.warmIvory
                    : AppColors.forestGreenDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedEntries(
    ThemeData theme,
    ColorScheme colors,
    List<PreservationEntry> filteredEntries,
  ) {
    final Map<String, List<PreservationEntry>> grouped =
        groupByMethod(filteredEntries);
    final List<MapEntry<String, List<PreservationEntry>>> sections = grouped.entries
        .where((MapEntry<String, List<PreservationEntry>> section) =>
            section.value.isNotEmpty)
        .toList();

    for (final MapEntry<String, List<PreservationEntry>> section in sections) {
      section.value.sort(
        (PreservationEntry first, PreservationEntry second) =>
            normalizeText(first.title).compareTo(normalizeText(second.title)),
      );
    }

    if (sections.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<EntriesProvider>().refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverFillRemaining(
              hasScrollBody: false,
              child: _emptyState(theme, colors, _clearFilters),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<EntriesProvider>().refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
        for (final MapEntry<String, List<PreservationEntry>> section in sections)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xs,
              ),
              child: _methodHeader(
                section.key,
                section.value.length,
                theme,
                colors,
              ),
            ),
          ),
        for (final MapEntry<String, List<PreservationEntry>> section in sections)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final PreservationEntry entry = section.value[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: EntryCard(
                      key: ValueKey<String>(entry.id),
                      entry: entry,
                      showImage: true,
                      showSummary: true,
                      onTap: () => _openDetail(entry),
                    ),
                  ),
                );
              },
              childCount: section.value.length,
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: AppSpacing.xxl)),
      ],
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
    final List<PreservationEntry> filteredEntries =
        _filterEntries(entries.entries);
    final bool hasActiveFilter =
        _searchQuery.trim().isNotEmpty || _selectedMethod != 'All';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'explore_record_fab',
        tooltip: 'Add entry',
        onPressed: _openAddEntry,
        icon: const Icon(Icons.add),
        label: const Text('RECORD'),
      ),
      body: Column(
        children: <Widget>[
          // Signature Forest Green editorial masthead
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.forestGreen,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.antiqueGold,
                  width: 1.5,
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const PreservaLogo(
                      emblemSize: 40,
                      fontSize: 18,
                      horizontal: true,
                      inverted: true,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Explore Heritage Traditions',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.warmIvory,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entries.entries.length} historic preservation methods across regions & eras',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: Column(
              children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                children: <Widget>[
                  AppTextField(
                    label: 'Search traditions',
                    hint: 'Name, region, era, or ingredient',
                    controller: _searchController,
                    icon: Icons.search,
                    textInputAction: TextInputAction.search,
                    onChanged: (String value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: EntriesProvider.filterMethods.length,
                      itemBuilder: (BuildContext context, int index) {
                        final String method =
                            EntriesProvider.filterMethods[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: ChoiceChip(
                            label: Text(method),
                            selected: _selectedMethod == method,
                            onSelected: (bool selected) {
                              if (selected) {
                                setState(() {
                                  _selectedMethod = method;
                                });
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<_ExploreView>(
                      segments: const <ButtonSegment<_ExploreView>>[
                        ButtonSegment<_ExploreView>(
                          value: _ExploreView.list,
                          label: Text('Gallery'),
                          icon: Icon(Icons.view_agenda_outlined),
                        ),
                        ButtonSegment<_ExploreView>(
                          value: _ExploreView.byMethod,
                          label: Text('By Category'),
                          icon: Icon(Icons.category_outlined),
                        ),
                      ],
                      selected: <_ExploreView>{_view},
                      onSelectionChanged: (Set<_ExploreView> selection) {
                        if (selection.isEmpty) {
                          return;
                        }
                        setState(() {
                          _view = selection.first;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        '${filteredEntries.length} ${filteredEntries.length == 1 ? 'tradition' : 'traditions'}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 1.0,
                        ),
                      ),
                      if (hasActiveFilter)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                          label: const Text('Clear'),
                        ),
                    ],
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
                  child: _view == _ExploreView.list
                      ? RefreshIndicator(
                          key: ValueKey<String>(
                            'list-${filteredEntries.length}-$_searchQuery-$_selectedMethod',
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
                            itemCount: filteredEntries.isEmpty
                                ? 1
                                : filteredEntries.length,
                            itemBuilder: (BuildContext context, int index) {
                              if (filteredEntries.isEmpty) {
                                return _emptyState(
                                  theme,
                                  colors,
                                  _clearFilters,
                                );
                              }

                              final PreservationEntry entry =
                                  filteredEntries[index];
                              final List<String> matchLabels =
                                  getMatchLabels(entry, _searchQuery);
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    EntryCard(
                                      key: ValueKey<String>(entry.id),
                                      entry: entry,
                                      showImage: true,
                                      showSummary: true,
                                      onTap: () => _openDetail(entry),
                                    ),
                                    if (matchLabels.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 4,
                                          left: 4,
                                        ),
                                        child: Text(
                                          'Matched: ${matchLabels.join(' · ')}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppColors.terracotta,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        )
                      : KeyedSubtree(
                          key: const ValueKey<String>('grouped'),
                          child: _buildGroupedEntries(
                            theme,
                            colors,
                            filteredEntries,
                          ),
                        ),
                ),
              ),
            ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

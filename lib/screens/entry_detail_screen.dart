import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import '../widgets/method_badge.dart';
import '../widgets/preserva_brand.dart';
import 'add_entry_screen.dart';
import 'preservation_guide_screen.dart';

class EntryDetailArguments {
  const EntryDetailArguments({
    required this.entry,
    required this.isFavorite,
  });

  final PreservationEntry entry;
  final bool isFavorite;
}

class _HeritageContext {
  const _HeritageContext({
    required this.history,
    required this.culture,
    required this.importance,
  });

  final String history;
  final String culture;
  final String importance;
}

_HeritageContext _heritageContextFor(PreservationEntry entry) {
  switch (entry.id) {
    case 'lacto-fermentation':
      return const _HeritageContext(
        history:
            'Practiced since the Neolithic era, salt-brine fermentation allowed agricultural communities to carry late-summer harvests safely through freezing winters without artificial cold.',
        culture:
            'From earthenware crocks in Central European cellars to communal autumn cabbage-shredding gatherings, lacto-fermentation anchors seasonal family kitchens and regional identity.',
        importance:
            'Requires minimal energy, reduces post-harvest food waste, concentrates bright flavor, and supports natural microbial diversity in traditional diets.',
      );
    case 'sun-drying':
      return const _HeritageContext(
        history:
            'Among humanity’s oldest preservation arts, solar dehydration flourished along the Mediterranean, Silk Road, and arid highlands wherever strong sunlight and dry breezes met abundant fruit harvests.',
        culture:
            'Woven trays laid across sun-warmed rooftops, courtyards, and stone walls remain a familiar seasonal ritual in coastal villages and mountain farms.',
        importance:
            'Removes the moisture needed for spoilage while keeping produce lightweight, transportable, and nutrient-dense for off-season cooking.',
      );
    case 'salt-curing':
      return const _HeritageContext(
        history:
            'Salt shaped ancient trade routes and maritime provisioning. Before refrigeration, heavy salting made coastal fish and autumn livestock viable for year-round nourishment and long voyages.',
        culture:
            'Traditional curing houses, winter smokehouses, and regional charcuterie recipes carry centuries of local craft passed down across fishing ports and agrarian estates.',
        importance:
            'Demonstrates how simple mineral control lowers water activity, protecting high-protein staples and preserving culinary craftsmanship.',
      );
    case 'smoking':
      return const _HeritageContext(
        history:
            'Born beside early hearth fires, wood-smoking combined gentle surface drying with aromatic compounds from native hardwoods to extend the keeping time of cured meats and fish.',
        culture:
            'The choice of wood—oak, beech, hickory, or fruitwood—links every smokehouse directly to the forests surrounding its community.',
        importance:
            'Pairs sensory richness with protective surface drying, helping preserve artisan cheeses, fish, and meats as distinctive regional delicacies.',
      );
    case 'root-cellaring':
      return const _HeritageContext(
        history:
            'Before domestic refrigerators, cool earth-insulated cellars, clamps, and dugouts provided steady humidity and near-freezing air throughout winter across northern climates.',
        culture:
            'Cellaring reflects an intimate knowledge of soil, frost dates, airflow, and architecture—turning ordinary barns and basements into living pantries.',
        importance:
            'A zero-electricity passive cooling strategy that keeps tubers, apples, and storage roots crisp for months with minimal processing.',
      );
    case 'oil-confit':
      return const _HeritageContext(
        history:
            'Refined in Gascony and southwestern France over centuries, confit transformed autumn poultry harvests into rich winter provisions sealed beneath rendered fat.',
        culture:
            'Historically stored in glazed earthenware pots inside cool larders, confit symbolizes rural generosity and slow, unhurried farmhouse cooking.',
        importance:
            'Illustrates the historic role of fat barriers and salt curing in safeguarding delicate meats prior to modern canning and refrigeration.',
      );
    case 'pickling-in-vinegar':
      return const _HeritageContext(
        history:
            'Referenced in ancient Mesopotamian tablets and Roman culinary texts such as Apicius, vinegar pickling traveled across trade empires as a bright, reliable acid barrier.',
        culture:
            'Glass pantry shelves lined with spiced onions, crisp cucumbers, and heritage peppers represent everyday hospitality and preserved garden abundance.',
        importance:
            'Acidification slows spoilage bacteria quickly while letting cooks capture peak-season crunch and regional spice blends.',
      );
    case 'sugar-preserving':
      return const _HeritageContext(
        history:
            'Originally developed in the medieval Middle East and Mediterranean where cane sugar met orchard fruit, syrups, marmalades, and jams soon became treasured winter table staples across Europe.',
        culture:
            'Copper jam pans, handwritten jar labels, and gifting homemade preserves remain enduring expressions of care between households.',
        importance:
            'Sugar binds free water in fruit, concentrating seasonal sweetness into shelf-stable preserves that extend short orchard harvests.',
      );
    default:
      return _HeritageContext(
        history:
            'Documented from ${entry.era.isEmpty ? 'historical tradition' : entry.era} in ${entry.region.isEmpty ? 'local kitchens' : entry.region}, representing living food preservation knowledge.',
        culture:
            'Family and regional ${entry.method.toLowerCase()} practices keep local ingredients, seasonal rhythms, and shared kitchen memory alive.',
        importance:
            'Preserving this tradition protects culinary biodiversity, reduces waste, and passes practical food skills to future generations.',
      );
  }
}

class EntryDetailScreen extends StatefulWidget {
  static const String routeName = '/entry-detail';

  const EntryDetailScreen({
    super.key,
    required this.entry,
    this.isFavorite = false,
  });

  final PreservationEntry entry;
  final bool isFavorite;

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  void _saveToFavorites() {
    final EntriesProvider entries = context.read<EntriesProvider>();
    final bool wasFavorite = entries.isFavorite(widget.entry.id);
    entries.toggleFavorite(widget.entry.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFavorite ? 'Removed from Favourites' : 'Saved to Favourites',
        ),
      ),
    );
  }

  void _openEdit(PreservationEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEntryScreen(entry: entry),
      ),
    );
  }

  void _openGuide(PreservationEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreservationGuideScreen(entry: entry),
      ),
    );
  }

  Future<void> _confirmDelete(PreservationEntry entry) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Delete "${entry.title}"?'),
          content: const Text(
            'This custom entry will be removed from your collection.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    context.read<EntriesProvider>().deleteEntry(entry.id);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Widget _sectionTitle(String title, ThemeData theme, ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.terracotta,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            title.toUpperCase(),
            style: AppTextStyles.labelMedium.copyWith(
              color: colors.primary,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String body,
    required ThemeData theme,
    required ColorScheme colors,
    Color? accentColor,
  }) {
    final Color accent = accentColor ?? AppColors.antiqueGoldMuted;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 15, color: AppColors.terracotta),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
                      fontSize: 9.5,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value.isEmpty ? 'Not specified' : value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bulletText(
    String text,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(
              Icons.circle,
              size: 6,
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepTile(
    int number,
    String text,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.forestGreen,
            child: Text(
              '$number',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.antiqueGold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final EntriesProvider entries = context.watch<EntriesProvider>();
    final PreservationEntry entry = entries.entries.firstWhere(
      (PreservationEntry item) => item.id == widget.entry.id,
      orElse: () => widget.entry,
    );
    final bool isFavorite = entries.isFavorite(entry.id);
    final bool isCustom = entries.isCustomEntry(entry.id);
    final bool hasSafetyNotes = entry.safetyNotes.trim().isNotEmpty;
    final _HeritageContext contextInfo = _heritageContextFor(entry);

    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                // Collapsible Hero Food Photograph AppBar
                SliverAppBar(
                  expandedHeight: 270,
                  pinned: true,
                  backgroundColor: AppColors.forestGreen,
                  iconTheme: const IconThemeData(color: AppColors.warmIvory),
                  actions: <Widget>[
                    IconButton(
                      tooltip: isFavorite
                          ? 'Remove from Favourites'
                          : 'Save to Favourites',
                      icon: Icon(
                        isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isFavorite
                            ? AppColors.antiqueGold
                            : AppColors.warmIvory,
                      ),
                      onPressed: _saveToFavorites,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          getEntryImageAsset(entry),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => ColoredBox(
                            color: getMethodColor(entry.method),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: <double>[0.0, 0.45, 1.0],
                              colors: <Color>[
                                Color(0x800F2820),
                                Color(0x330F2820),
                                Color(0xF00F2820),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: AppSpacing.xl,
                          right: AppSpacing.xl,
                          bottom: AppSpacing.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              MethodBadge(method: entry.method),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                entry.title,
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: AppColors.warmIvory,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.public,
                                    size: 14,
                                    color: AppColors.antiqueGold,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      entry.region.isEmpty
                                          ? 'Heritage origin'
                                          : entry.region,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.cream
                                            .withValues(alpha: 0.92),
                                      ),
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
                ),

                // Detailed Food Information Body
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      <Widget>[
                        // Quick Region & Era cards
                        Row(
                          children: <Widget>[
                            _metaChip(
                              icon: Icons.public,
                              label: 'Region of Origin',
                              value: entry.region,
                              theme: theme,
                              colors: colors,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _metaChip(
                              icon: Icons.history_edu,
                              label: 'Era / Lineage',
                              value: entry.era,
                              theme: theme,
                              colors: colors,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Overview / Summary
                        _sectionTitle('Overview', theme, colors),
                        Text(
                          entry.summary.isEmpty
                              ? 'A documented traditional food preservation technique.'
                              : entry.summary,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurface,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const ArchivalRule(color: AppColors.antiqueGold),
                        const SizedBox(height: AppSpacing.lg),

                        // History, Culture & Importance
                        _sectionTitle(
                          'Heritage & Significance',
                          theme,
                          colors,
                        ),
                        _infoCard(
                          icon: Icons.auto_stories_outlined,
                          title: 'History',
                          body: contextInfo.history,
                          accentColor: AppColors.forestGreen,
                          theme: theme,
                          colors: colors,
                        ),
                        _infoCard(
                          icon: Icons.groups_outlined,
                          title: 'Culture',
                          body: contextInfo.culture,
                          accentColor: AppColors.terracotta,
                          theme: theme,
                          colors: colors,
                        ),
                        _infoCard(
                          icon: Icons.workspace_premium_outlined,
                          title: 'Importance',
                          body: contextInfo.importance,
                          accentColor: AppColors.antiqueGoldMuted,
                          theme: theme,
                          colors: colors,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Ingredients
                        _sectionTitle('Ingredients', theme, colors),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: colors.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: entry.ingredients.isEmpty
                                ? <Widget>[
                                    Text(
                                      'No ingredients listed.',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ]
                                : entry.ingredients
                                    .map(
                                      (String item) =>
                                          _bulletText(item, theme, colors),
                                    )
                                    .toList(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Preservation Method & Steps
                        _sectionTitle(
                          'Preservation Method: ${entry.method}',
                          theme,
                          colors,
                        ),
                        for (int index = 0; index < entry.steps.length; index++)
                          _stepTile(
                            index + 1,
                            entry.steps[index],
                            theme,
                            colors,
                          ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _openGuide(entry),
                            icon: const Icon(Icons.checklist_rounded),
                            label: const Text('START BEGINNER STEP-BY-STEP GUIDE'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Storage Information
                        _sectionTitle('Storage Information', theme, colors),
                        _infoCard(
                          icon: Icons.inventory_2_outlined,
                          title: 'Keeping Time & Conditions',
                          body: entry.storageLife.isEmpty
                              ? 'Store in clean, airtight containers according to the tested method.'
                              : entry.storageLife,
                          accentColor: AppColors.forestGreenSoft,
                          theme: theme,
                          colors: colors,
                        ),

                        // Safety Notes
                        if (hasSafetyNotes)
                          Container(
                            margin: const EdgeInsets.only(top: AppSpacing.xs),
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: colors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.antiqueGold,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(
                                  Icons.shield_outlined,
                                  color: AppColors.terracotta,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'SAFETY NOTES',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: AppColors.terracottaDark,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        entry.safetyNotes,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: colors.onTertiaryContainer,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),

                        // Source Note
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(
                              Icons.menu_book_outlined,
                              size: 16,
                              color: AppColors.antiqueGoldMuted,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Source: ${entry.sourceNote}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const ArchivalRule(color: AppColors.antiqueGold),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: PreservaLogo(
                            emblemSize: 40,
                            fontSize: 15,
                            horizontal: true,
                            inverted: theme.brightness == Brightness.dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(
                top: BorderSide(
                  color: AppColors.antiqueGold.withValues(alpha: 0.45),
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (isCustom)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openEdit(entry),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('EDIT'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmDelete(entry),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('DELETE'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.error,
                              side: BorderSide(color: colors.error),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveToFavorites,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(
                      isFavorite
                          ? 'REMOVE FROM FAVOURITES'
                          : 'SAVE TO FAVOURITES',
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

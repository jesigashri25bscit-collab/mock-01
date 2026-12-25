import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import '../widgets/method_badge.dart';

class _MethodGuideMeta {
  const _MethodGuideMeta({
    required this.difficulty,
    required this.activeTime,
    required this.equipment,
    required this.precautions,
  });

  final String difficulty;
  final String activeTime;
  final List<String> equipment;
  final List<String> precautions;
}

_MethodGuideMeta _guideMetaFor(PreservationEntry entry) {
  switch (entry.method) {
    case 'Fermenting':
      return const _MethodGuideMeta(
        difficulty: 'Beginner Friendly',
        activeTime: '20–30 min prep · Days to weeks ferment',
        equipment: <String>[
          'Clean wide-mouth glass jar or ceramic crock',
          'Fermentation weight or small clean jar to submerge food',
          'Lid or breathable cloth with rubber band',
          'Large mixing bowl and wooden spoon',
          'Digital kitchen scale (for accurate salt ratio)',
          'Sharp chef’s knife and cutting board',
        ],
        precautions: <String>[
          'Wash your hands, jars, and tools with hot soapy water before starting.',
          'Always use non-iodized salt—iodine can slow beneficial bacteria.',
          'Keep every piece of vegetable fully submerged beneath the brine.',
          'Leave 2–3 cm (1 inch) of empty space at the top for bubbling.',
          'Discard the batch if you see fuzzy mold or smell anything foul or rotten.',
        ],
      );
    case 'Drying':
      return const _MethodGuideMeta(
        difficulty: 'Beginner Friendly',
        activeTime: '15–25 min prep · 1–4 days drying',
        equipment: <String>[
          'Mesh drying screens, baking racks, or dehydrator trays',
          'Thin muslin or cheesecloth (to protect from insects)',
          'Sharp slicing knife or mandoline',
          'Clean kitchen towels for patting dry',
          'Airtight glass jars or sealed storage bags',
        ],
        precautions: <String>[
          'Cut slices to an even thickness so every piece finishes drying together.',
          'Choose bright, low-humidity days or finish indoors with a dehydrator/low oven.',
          'Never seal food while it is still warm—moisture creates condensation and mold.',
          'Condition dried food in a jar for a few days and check daily for dampness.',
          'Discard any piece that feels soft, sticky in an unusual way, or shows mold.',
        ],
      );
    case 'Pickling':
      return const _MethodGuideMeta(
        difficulty: 'Beginner Friendly',
        activeTime: '25–35 min prep · Ready in 1–7 days',
        equipment: <String>[
          'Clean heat-safe glass jars with tight lids',
          'Non-reactive saucepan (stainless steel or enamel)',
          'Measuring cups and spoons',
          'Wide-mouth canning funnel (optional, keeps rims clean)',
          'Sharp knife, cutting board, and clean tongs',
        ],
        precautions: <String>[
          'Always use vinegar labeled 5% acidity so pickles stay safely acidic.',
          'Avoid reactive pots like aluminum or cast iron when heating vinegar.',
          'Do not skip salt or dilute vinegar below what a tested recipe recommends.',
          'Refrigerate quick pickles promptly and keep them chilled after opening.',
          'Discard any jar with a bulging lid, leaking seal, cloudiness, or off odor.',
        ],
      );
    case 'Curing':
      return const _MethodGuideMeta(
        difficulty: 'Intermediate',
        activeTime: '20–40 min prep · Days to weeks cure',
        equipment: <String>[
          'Digital kitchen scale (essential for accurate curing)',
          'Non-reactive tray, ceramic dish, or clean curing crock',
          'Wire cooling rack placed inside a pan for drainage',
          'Clean kitchen paper towels',
          'Food-safe wrapping or airtight glass containers',
          'Refrigerator thermometer to monitor cold temperatures',
        ],
        precautions: <String>[
          'Follow a tested recipe and weigh both food and curing salt accurately.',
          'Keep curing meat or fish consistently cold (below 4 °C / 40 °F) unless validated.',
          'Use separate boards and knives for raw proteins and ready-to-eat foods.',
          'Sanitize every surface thoroughly before and after handling raw food.',
          'When in doubt about odor, color, or temperature history, throw it out.',
        ],
      );
    case 'Smoking':
      return const _MethodGuideMeta(
        difficulty: 'Intermediate',
        activeTime: '30–45 min setup · Hours smoking',
        equipment: <String>[
          'Vented outdoor smoker or covered kettle grill',
          'Dry hardwood chips or chunks (oak, hickory, beech, or fruitwood)',
          'Wire racks or clean stainless hooks',
          'Instant-read digital food thermometer',
          'Heat-resistant gloves and long tongs',
          'Butcher paper or airtight wrap for cooling',
        ],
        precautions: <String>[
          'Always smoke outdoors in a well-ventilated space away from buildings.',
          'Never use softwoods (like pine or cedar) or chemically treated wood.',
          'Keep your smoker temperature steady and verify internal temperatures with a probe.',
          'Remember that smoke adds flavor—it does not replace curing or refrigeration.',
          'Cool smoked foods promptly and store chilled unless shelf-stability is verified.',
        ],
      );
    case 'Cold Storage':
      return const _MethodGuideMeta(
        difficulty: 'Beginner Friendly',
        activeTime: '20–30 min sorting · Stores for months',
        equipment: <String>[
          'Slatted wooden crates, woven baskets, or ventilated bins',
          'Clean, dry sand, sawdust, or fresh straw for layering',
          'Soft brush to gently remove loose soil',
          'Room thermometer and humidity gauge (hygrometer)',
          'Dark, cool pantry, basement, or unheated room',
        ],
        precautions: <String>[
          'Only store firm, unbruised produce—one damaged item can spoil the crate.',
          'Do not wash root vegetables before cellaring; brush off dry dirt instead.',
          'Keep potatoes in complete darkness so they do not turn green.',
          'Check stored crates every week or two and remove any softening items right away.',
          'Maintain airflow so excess condensation does not drip onto the harvest.',
        ],
      );
    default:
      return const _MethodGuideMeta(
        difficulty: 'Beginner Friendly',
        activeTime: '20–30 min prep',
        equipment: <String>[
          'Clean glass jars or airtight food containers',
          'Measuring cups, spoons, or kitchen scale',
          'Clean knife and cutting board',
          'Labels and marker to record the date',
        ],
        precautions: <String>[
          'Start with fresh, clean ingredients and thoroughly washed utensils.',
          'Follow measured ratios closely and label every batch with the date.',
          'Store in a cool, dark, or refrigerated space as appropriate.',
          'Discard any food showing mold, unusual odors, or leaking containers.',
        ],
      );
  }
}

class PreservationGuideScreen extends StatefulWidget {
  const PreservationGuideScreen({
    super.key,
    required this.entry,
  });

  final PreservationEntry entry;

  @override
  State<PreservationGuideScreen> createState() =>
      _PreservationGuideScreenState();
}

class _PreservationGuideScreenState extends State<PreservationGuideScreen> {
  final Set<int> _checkedIngredients = <int>{};
  final Set<int> _checkedEquipment = <int>{};
  final Set<int> _completedSteps = <int>{};

  late final _MethodGuideMeta _meta;

  @override
  void initState() {
    super.initState();
    _meta = _guideMetaFor(widget.entry);
  }

  double get _progress {
    final int total = widget.entry.steps.length;
    if (total == 0) {
      return 0;
    }
    return _completedSteps.length / total;
  }

  bool get _allStepsDone =>
      widget.entry.steps.isNotEmpty &&
      _completedSteps.length == widget.entry.steps.length;

  void _resetChecklist() {
    setState(() {
      _checkedIngredients.clear();
      _checkedEquipment.clear();
      _completedSteps.clear();
    });
  }

  Widget _sectionHeading(
    String title,
    IconData icon,
    ThemeData theme,
    ColorScheme colors, {
    String? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.terracotta),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.labelMedium.copyWith(
                color: colors.primary,
                letterSpacing: 1.4,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: AppTextStyles.labelSmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Widget _checkItem({
    required bool checked,
    required String text,
    required VoidCallback onTap,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: checked ? AppColors.forestGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: checked ? AppColors.forestGreen : colors.outline,
                  width: 1.4,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.antiqueGold,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: checked ? colors.onSurfaceVariant : colors.onSurface,
                  decoration: checked ? TextDecoration.lineThrough : null,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCard({
    required int index,
    required String text,
    required int totalSteps,
    required ThemeData theme,
    required ColorScheme colors,
  }) {
    final bool isDone = _completedSteps.contains(index);
    final bool isDark = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: isDone
            ? (isDark
                ? AppColors.forestGreenSoft.withValues(alpha: 0.45)
                : AppColors.cream.withValues(alpha: 0.55))
            : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isDone
              ? AppColors.antiqueGold
              : colors.outlineVariant,
          width: isDone ? 1.4 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          setState(() {
            if (!isDone) {
              _completedSteps.add(index);
            } else {
              _completedSteps.remove(index);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: 16,
                backgroundColor:
                    isDone ? AppColors.antiqueGold : AppColors.forestGreen,
                child: isDone
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.forestGreenDeep,
                      )
                    : Text(
                        '${index + 1}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.antiqueGold,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      formatStepLabel(index + 1, totalSteps).toUpperCase(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDone
                            ? AppColors.antiqueGoldMuted
                            : AppColors.terracotta,
                        fontSize: 9.5,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDone
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      isDone ? 'Completed · tap to undo' : 'Tap to mark done',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final PreservationEntry entry = widget.entry;
    final int totalSteps = entry.steps.length;
    final EntriesProvider entriesProvider = context.watch<EntriesProvider>();
    final bool isFavorite = entriesProvider.isFavorite(entry.id);

    final List<String> precautions = <String>[
      if (entry.safetyNotes.trim().isNotEmpty) entry.safetyNotes.trim(),
      ..._meta.precautions,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Step-by-Step Guide'),
        actions: <Widget>[
          IconButton(
            tooltip:
                isFavorite ? 'Remove from Favourites' : 'Save to Favourites',
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.terracotta : AppColors.antiqueGold,
            ),
            onPressed: () {
              final bool wasFavorite = entriesProvider.isFavorite(entry.id);
              entriesProvider.toggleFavorite(entry.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    wasFavorite
                        ? 'Removed "${entry.title}" from Favourites'
                        : 'Saved "${entry.title}" to Favourites',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Reset checklist',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: _resetChecklist,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // Progress & Guide Summary Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            decoration: const BoxDecoration(
              color: AppColors.forestGreen,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.antiqueGold,
                  width: 1.2,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Image.asset(
                        getEntryImageAsset(entry),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 56,
                          height: 56,
                          color: getMethodColor(entry.method),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.warmIvory,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              MethodBadge(method: entry.method),
                              Text(
                                _meta.difficulty,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.antiqueGold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: AppColors.cream,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _meta.activeTime,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    Text(
                      '${_completedSteps.length}/$totalSteps done',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.antiqueGold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 6,
                    backgroundColor: AppColors.cream.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.antiqueGold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Beginner-Friendly Guide
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: <Widget>[
                // Ingredients Checklist
                _sectionHeading(
                  '1. Gather Ingredients',
                  Icons.eco_outlined,
                  theme,
                  colors,
                  trailing:
                      '${_checkedIngredients.length}/${entry.ingredients.length}',
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: entry.ingredients.isEmpty
                      ? Text(
                          'No ingredients listed for this guide.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        )
                      : Column(
                          children: List<Widget>.generate(
                            entry.ingredients.length,
                            (int index) => _checkItem(
                              checked: _checkedIngredients.contains(index),
                              text: entry.ingredients[index],
                              onTap: () {
                                setState(() {
                                  if (!_checkedIngredients.remove(index)) {
                                    _checkedIngredients.add(index);
                                  }
                                });
                              },
                              theme: theme,
                              colors: colors,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Equipment Checklist
                _sectionHeading(
                  '2. Prepare Equipment',
                  Icons.kitchen_outlined,
                  theme,
                  colors,
                  trailing:
                      '${_checkedEquipment.length}/${_meta.equipment.length}',
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    children: List<Widget>.generate(
                      _meta.equipment.length,
                      (int index) => _checkItem(
                        checked: _checkedEquipment.contains(index),
                        text: _meta.equipment[index],
                        onTap: () {
                          setState(() {
                            if (!_checkedEquipment.remove(index)) {
                              _checkedEquipment.add(index);
                            }
                          });
                        },
                        theme: theme,
                        colors: colors,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Step-by-step Preparation
                _sectionHeading(
                  '3. Preparation Steps',
                  Icons.format_list_numbered_rounded,
                  theme,
                  colors,
                  trailing: '${_completedSteps.length}/$totalSteps',
                ),
                for (int index = 0; index < totalSteps; index++)
                  _stepCard(
                    index: index,
                    text: entry.steps[index],
                    totalSteps: totalSteps,
                    theme: theme,
                    colors: colors,
                  ),

                if (_allStepsDone)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.xl),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.antiqueGold),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.celebration_outlined,
                          color: AppColors.antiqueGold,
                          size: 28,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Well done!',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppColors.warmIvory,
                                ),
                              ),
                              Text(
                                'Label your batch with today’s date and review the precautions below before storing.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.cream,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: AppSpacing.sm),

                // Safety Precautions
                _sectionHeading(
                  '4. Safety Precautions',
                  Icons.shield_outlined,
                  theme,
                  colors,
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.tertiaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.antiqueGold),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: precautions
                        .map(
                          (String tip) => Padding(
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
                                    tip,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onTertiaryContainer,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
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

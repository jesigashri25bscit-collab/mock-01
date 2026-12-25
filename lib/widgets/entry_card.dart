import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/preservation_entry.dart';
import '../providers/entries_provider.dart';
import '../theme/app_theme.dart';
import '../utils/entry_utils.dart';
import 'method_badge.dart';

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: AppColors.antiqueGoldMuted),
        const SizedBox(width: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.showImage = false,
    this.showSummary = false,
  });

  final PreservationEntry entry;
  final VoidCallback? onTap;
  final bool showImage;
  final bool showSummary;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color methodColor = getMethodColor(entry.method);
    final bool hasSafetyNotes = entry.safetyNotes.trim().isNotEmpty;
    final bool hasSummary = showSummary && entry.summary.trim().isNotEmpty;

    return Consumer<EntriesProvider>(
      builder: (BuildContext context, EntriesProvider entries, _) {
        final bool isBookmarked = entries.isFavorite(entry.id);

        if (showImage) {
          return Card(
            color: colors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              side: BorderSide(
                color: isDark
                    ? AppColors.antiqueGold.withValues(alpha: 0.35)
                    : AppColors.borderLight,
                width: 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              splashColor: AppColors.cream.withValues(alpha: 0.45),
              highlightColor: AppColors.cream.withValues(alpha: 0.2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    height: 158,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.asset(
                          getEntryImageAsset(entry),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => ColoredBox(
                            color: methodColor,
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: <double>[0.0, 0.55, 1.0],
                              colors: <Color>[
                                Color(0x400F2820),
                                Color(0x260F2820),
                                Color(0xBF0F2820),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: AppSpacing.sm,
                          left: AppSpacing.sm,
                          child: MethodBadge(method: entry.method),
                        ),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: Material(
                            color: AppColors.forestGreenDeep
                                .withValues(alpha: 0.72),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: isBookmarked
                                  ? 'Remove bookmark'
                                  : 'Bookmark entry',
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (Widget child,
                                    Animation<double> animation) {
                                  return ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  );
                                },
                                child: Icon(
                                  key: ValueKey<bool>(isBookmarked),
                                  isBookmarked
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  size: 20,
                                  color: isBookmarked
                                      ? AppColors.antiqueGold
                                      : AppColors.warmIvory,
                                ),
                              ),
                              constraints: const BoxConstraints.tightFor(
                                width: 38,
                                height: 38,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                final bool wasBookmarked =
                                    entries.isFavorite(entry.id);
                                entries.toggleFavorite(entry.id);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        wasBookmarked
                                            ? 'Removed "${entry.title}" from Favourites'
                                            : 'Saved "${entry.title}" to Favourites',
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                              },
                            ),
                          ),
                        ),
                        if (hasSafetyNotes)
                          Positioned(
                            bottom: AppSpacing.sm,
                            left: AppSpacing.sm,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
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
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.shield_outlined,
                                    size: 12,
                                    color: AppColors.antiqueGold,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'SAFETY NOTES',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.warmIvory,
                                      fontSize: 9,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        if (hasSummary) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            entry.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          height: 1,
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.cream,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            _MetaLine(
                              icon: Icons.public,
                              text: entry.region,
                              color: colors.onSurfaceVariant,
                            ),
                            _MetaLine(
                              icon: Icons.history_edu,
                              text: entry.era,
                              color: colors.onSurfaceVariant,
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

        return Card(
          color: colors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(
              color: isDark
                  ? AppColors.antiqueGold.withValues(alpha: 0.25)
                  : AppColors.borderLight,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Archival colored folio spine
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: methodColor,
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onTap,
                    splashColor: AppColors.cream.withValues(alpha: 0.5),
                    highlightColor: AppColors.cream.withValues(alpha: 0.25),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    entry.title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: isBookmarked
                                    ? 'Remove bookmark'
                                    : 'Bookmark entry',
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (Widget child,
                                      Animation<double> animation) {
                                    return ScaleTransition(
                                      scale: animation,
                                      child: child,
                                    );
                                  },
                                  child: Icon(
                                    key: ValueKey<bool>(isBookmarked),
                                    isBookmarked
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: isBookmarked
                                        ? AppColors.terracotta
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 44,
                                  height: 44,
                                ),
                                onPressed: () {
                                  final bool wasBookmarked =
                                      entries.isFavorite(entry.id);
                                  entries.toggleFavorite(entry.id);
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          wasBookmarked
                                              ? 'Removed "${entry.title}" from Favourites'
                                              : 'Saved "${entry.title}" to Favourites',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              MethodBadge(method: entry.method),
                              if (hasSafetyNotes)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.tertiaryContainer,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    border: Border.all(
                                      color: AppColors.antiqueGold
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.shield_outlined,
                                        size: 13,
                                        color: isDark
                                            ? AppColors.antiqueGold
                                            : AppColors.antiqueGoldMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'SAFETY NOTES',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: colors.onTertiaryContainer,
                                          fontSize: 9.5,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (hasSummary) ...<Widget>[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              entry.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            height: 1,
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.cream,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: Wrap(
                              spacing: AppSpacing.md,
                              runSpacing: AppSpacing.xs,
                              children: <Widget>[
                                _MetaLine(
                                  icon: Icons.public,
                                  text: entry.region,
                                  color: colors.onSurfaceVariant,
                                ),
                                _MetaLine(
                                  icon: Icons.history_edu,
                                  text: entry.era,
                                  color: colors.onSurfaceVariant,
                                ),
                                _MetaLine(
                                  icon: Icons.schedule,
                                  text: entry.storageLife,
                                  color: colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

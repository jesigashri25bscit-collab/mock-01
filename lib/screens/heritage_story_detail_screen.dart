import 'package:flutter/material.dart';

import '../data/heritage_stories.dart';
import '../theme/app_theme.dart';
import '../widgets/method_badge.dart';
import '../widgets/preserva_brand.dart';
import 'explore_screen.dart';

class HeritageStoryDetailScreen extends StatelessWidget {
  const HeritageStoryDetailScreen({
    super.key,
    required this.story,
  });

  final HeritageStory story;

  Widget _sectionHeading(String title, ThemeData theme, ColorScheme colors) {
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.forestGreen,
            iconTheme: const IconThemeData(color: AppColors.warmIvory),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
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
                        stops: <double>[0.0, 0.45, 1.0],
                        colors: <Color>[
                          Color(0x800F2820),
                          Color(0x400F2820),
                          Color(0xF20F2820),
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
                        Row(
                          children: <Widget>[
                            MethodBadge(method: story.methodTag),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              story.readTime.toUpperCase(),
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.antiqueGold,
                                fontSize: 9.5,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          story.title,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: AppColors.warmIvory,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${story.region} · ${story.era}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                <Widget>[
                  // Pull quote
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: const Border(
                        left: BorderSide(
                          color: AppColors.antiqueGold,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Text(
                      story.openingQuote,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTextStyles.displayFontFamily,
                        fontFamilyFallback: AppTextStyles.displayFontFallback,
                        fontStyle: FontStyle.italic,
                        color: colors.onSurface,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  _sectionHeading('Historical Origins', theme, colors),
                  Text(
                    story.history,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  _sectionHeading('Cultural Significance', theme, colors),
                  Text(
                    story.culturalSignificance,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  _sectionHeading('Traditional Practices', theme, colors),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.antiqueGold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      children: story.traditionalPractices
                          .map(
                            (String practice) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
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
                                      practice,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.onSurface,
                                        height: 1.5,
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
                  const SizedBox(height: AppSpacing.xl),

                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExploreScreen(
                            initialMethod: story.methodTag,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.explore_outlined),
                    label: Text(
                      'EXPLORE ${story.methodTag.toUpperCase()} GUIDES',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const ArchivalRule(color: AppColors.antiqueGold),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: PreservaLogo(
                      emblemSize: 38,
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
    );
  }
}

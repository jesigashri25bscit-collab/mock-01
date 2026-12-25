import 'package:flutter/material.dart';

import '../data/regional_traditions.dart';
import '../theme/app_theme.dart';
import '../widgets/method_badge.dart';
import '../widgets/preserva_brand.dart';
import 'explore_screen.dart';

class RegionDetailScreen extends StatelessWidget {
  const RegionDetailScreen({
    super.key,
    required this.region,
  });

  final IndianRegion region;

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
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.forestGreen,
            iconTheme: const IconThemeData(color: AppColors.warmIvory),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.antiqueGold,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            'REGIONAL HERITAGE · INDIA',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.forestGreenDeep,
                              fontSize: 9.5,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          region.name,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: AppColors.warmIvory,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          region.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.92),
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
                  _sectionHeading('Cultural Heritage', theme, colors),
                  Text(
                    region.culturalDescription,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.antiqueGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.wb_sunny_outlined,
                          size: 20,
                          color: AppColors.terracotta,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Climate & Pantry Wisdom',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                region.climateNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  _sectionHeading(
                    'Signature Preserved Foods',
                    theme,
                    colors,
                  ),
                  for (final RegionalFood food in region.signatureFoods)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  food.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontFamily: AppTextStyles.displayFontFamily,
                                    fontFamilyFallback:
                                        AppTextStyles.displayFontFallback,
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              MethodBadge(method: food.method),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            food.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),

                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ExploreScreen(
                            initialMethod: region.recommendedMethod,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.explore_outlined),
                    label: Text(
                      'EXPLORE ${region.recommendedMethod.toUpperCase()} TECHNIQUES',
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

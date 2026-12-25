import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Data model for a **Preserva** food category card.
class FoodCategoryItem {
  const FoodCategoryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.method,
    required this.query,
    required this.accentColor,
    this.imageAsset,
    this.artworkType,
  });

  final String id;
  final String title;
  final String subtitle;
  final String method;
  final String query;
  final Color accentColor;
  final String? imageAsset;
  final CategoryArtworkType? artworkType;
}

enum CategoryArtworkType {
  drinks,
  fruits,
  snacks,
}

/// The six signature **Preserva** food heritage categories.
const List<FoodCategoryItem> kPreservaFoodCategories = <FoodCategoryItem>[
  FoodCategoryItem(
    id: 'pickles',
    title: 'Pickles',
    subtitle: 'Tangy brines & spices',
    method: 'Pickling',
    query: 'vinegar',
    accentColor: Color(0xFF8C7338),
    imageAsset: 'assets/images/method_pickling.jpg',
  ),
  FoodCategoryItem(
    id: 'fermented-foods',
    title: 'Fermented Foods',
    subtitle: 'Wild cultures & crocks',
    method: 'Fermenting',
    query: '',
    accentColor: AppColors.terracotta,
    imageAsset: 'assets/images/featured_fermentation.jpg',
  ),
  FoodCategoryItem(
    id: 'dried-foods',
    title: 'Dried Foods',
    subtitle: 'Sun, air & herbs',
    method: 'Drying',
    query: '',
    accentColor: AppColors.antiqueGold,
    imageAsset: 'assets/images/method_drying.jpg',
  ),
  FoodCategoryItem(
    id: 'traditional-drinks',
    title: 'Traditional Drinks',
    subtitle: 'Shrubs, kvass & brews',
    method: 'Fermenting',
    query: 'water',
    accentColor: AppColors.forestGreenSoft,
    artworkType: CategoryArtworkType.drinks,
  ),
  FoodCategoryItem(
    id: 'preserved-fruits',
    title: 'Preserved Fruits',
    subtitle: 'Jams, compotes & sugar',
    method: 'Curing',
    query: 'fruit',
    accentColor: AppColors.terracottaDark,
    artworkType: CategoryArtworkType.fruits,
  ),
  FoodCategoryItem(
    id: 'traditional-snacks',
    title: 'Traditional Snacks',
    subtitle: 'Cured bites & roots',
    method: 'All',
    query: 'salt',
    accentColor: AppColors.antiqueGoldMuted,
    imageAsset: 'assets/images/cat_traditional_snacks.jpg',
    artworkType: CategoryArtworkType.snacks,
  ),
];

/// Attractive editorial card for each food category, supporting either a
/// photographic asset or bespoke vector botanical artwork.
class FoodCategoryCard extends StatelessWidget {
  const FoodCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  final FoodCategoryItem category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.antiqueGold.withValues(alpha: 0.55),
            width: 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.forestGreenDeep.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Unique visual background per category
            if (category.imageAsset != null)
              Image.asset(
                category.imageAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _CategoryArtworkCanvas(
                  type: category.artworkType ?? CategoryArtworkType.fruits,
                ),
              )
            else
              _CategoryArtworkCanvas(
                type: category.artworkType ?? CategoryArtworkType.drinks,
              ),

            // Deep Forest Green bottom scrim for crisp typography
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.0, 0.42, 1.0],
                  colors: <Color>[
                    Color(0x1A0F2820),
                    Color(0x660F2820),
                    Color(0xEB0F2820),
                  ],
                ),
              ),
            ),

            // Top-right corner accent dot
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.forestGreen.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.antiqueGold.withValues(alpha: 0.7),
                  ),
                ),
                child: const Icon(
                  Icons.arrow_outward_rounded,
                  size: 13,
                  color: AppColors.antiqueGold,
                ),
              ),
            ),

            // Category title & subtitle
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 22,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: category.accentColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.warmIvory,
                      fontFamily: AppTextStyles.displayFontFamily,
                      fontFamilyFallback: AppTextStyles.displayFontFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.88),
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
  }
}

class _CategoryArtworkCanvas extends StatelessWidget {
  const _CategoryArtworkCanvas({required this.type});

  final CategoryArtworkType type;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CategoryIllustrationPainter(type: type),
      child: const SizedBox.expand(),
    );
  }
}

class _CategoryIllustrationPainter extends CustomPainter {
  const _CategoryIllustrationPainter({required this.type});

  final CategoryArtworkType type;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final double cx = size.width * 0.5;
    final double cy = size.height * 0.38;

    // Cohesive heritage gradient backgrounds tailored to each category
    final LinearGradient bg = switch (type) {
      CategoryArtworkType.drinks => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1F4E40), Color(0xFF122F26)],
        ),
      CategoryArtworkType.fruits => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF9E4B2E), Color(0xFF4F2418)],
        ),
      CategoryArtworkType.snacks => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF8C6C33), Color(0xFF3E3018)],
        ),
    };
    canvas.drawRect(bounds, Paint()..shader = bg.createShader(bounds));

    // Soft halo ring
    canvas.drawCircle(
      Offset(cx, cy),
      size.shortestSide * 0.30,
      Paint()
        ..color = AppColors.antiqueGold.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      size.shortestSide * 0.30,
      Paint()
        ..color = AppColors.antiqueGold.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final Paint ivoryStroke = Paint()
      ..color = AppColors.warmIvory
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case CategoryArtworkType.drinks:
        // Vintage swing-top bottle silhouette
        final Path bottle = Path()
          ..moveTo(cx - 6, cy - 26)
          ..lineTo(cx + 6, cy - 26)
          ..lineTo(cx + 6, cy - 12)
          ..quadraticBezierTo(cx + 18, cy - 4, cx + 18, cy + 8)
          ..lineTo(cx + 18, cy + 26)
          ..quadraticBezierTo(cx + 18, cy + 32, cx + 12, cy + 32)
          ..lineTo(cx - 12, cy + 32)
          ..quadraticBezierTo(cx - 18, cy + 32, cx - 18, cy + 26)
          ..lineTo(cx - 18, cy + 8)
          ..quadraticBezierTo(cx - 18, cy - 4, cx - 6, cy - 12)
          ..close();
        canvas.drawPath(
          bottle,
          Paint()..color = AppColors.antiqueGold.withValues(alpha: 0.25),
        );
        canvas.drawPath(bottle, ivoryStroke);
        // Amber liquid level
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(cx - 14, cy + 6, cx + 14, cy + 28),
            const Radius.circular(4),
          ),
          Paint()..color = AppColors.antiqueGold.withValues(alpha: 0.8),
        );
        // Swing-top cap
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy - 28), width: 16, height: 6),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.terracotta,
        );
        // Citrus slice star garnish
        canvas.drawCircle(
          Offset(cx + 22, cy + 16),
          9,
          Paint()..color = AppColors.antiqueGold,
        );
        canvas.drawCircle(
          Offset(cx + 22, cy + 16),
          6.5,
          Paint()
            ..color = AppColors.forestGreen
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        break;

      case CategoryArtworkType.fruits:
        // Two heirloom figs / preserved fruits + leaf sprig
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx - 12, cy + 6), width: 28, height: 32),
          Paint()..color = AppColors.antiqueGold.withValues(alpha: 0.9),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + 12, cy + 10), width: 28, height: 30),
          Paint()..color = AppColors.cream.withValues(alpha: 0.92),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + 12, cy + 10), width: 28, height: 30),
          Paint()
            ..color = AppColors.terracottaDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        // Inner ruby seed center on right fig
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + 12, cy + 12), width: 14, height: 16),
          Paint()..color = AppColors.terracotta.withValues(alpha: 0.85),
        );
        // Botanical crown leaf
        final Path leaf = Path()
          ..moveTo(cx - 2, cy - 10)
          ..quadraticBezierTo(cx + 8, cy - 28, cx + 18, cy - 22)
          ..quadraticBezierTo(cx + 10, cy - 8, cx - 2, cy - 10);
        canvas.drawPath(leaf, Paint()..color = AppColors.forestGreenSoft);
        canvas.drawLine(
          Offset(cx - 2, cy - 10),
          Offset(cx - 8, cy - 22),
          ivoryStroke,
        );
        break;

      case CategoryArtworkType.snacks:
        // Rustic ceramic bowl with spiced seeds & crisp crackers
        final Path bowl = Path()
          ..moveTo(cx - 28, cy + 4)
          ..quadraticBezierTo(cx - 26, cy + 28, cx, cy + 28)
          ..quadraticBezierTo(cx + 26, cy + 28, cx + 28, cy + 4)
          ..close();
        canvas.drawPath(bowl, Paint()..color = AppColors.terracotta);
        canvas.drawPath(bowl, ivoryStroke);
        // Crispy heritage crackers peeking from bowl
        for (final double angle in <double>[-0.45, 0.0, 0.42]) {
          canvas.save();
          canvas.translate(cx + angle * 22, cy - 4);
          canvas.rotate(angle);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 16, height: 22),
              const Radius.circular(4),
            ),
            Paint()..color = AppColors.cream,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 16, height: 22),
              const Radius.circular(4),
            ),
            Paint()
              ..color = AppColors.antiqueGoldMuted
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          );
          canvas.restore();
        }
        // Decorative star seed sparkles
        for (int i = 0; i < 4; i++) {
          final double a = i * (math.pi / 2) + 0.5;
          canvas.drawCircle(
            Offset(cx + math.cos(a) * 32, cy + math.sin(a) * 18 - 8),
            2.2,
            Paint()..color = AppColors.antiqueGold,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryIllustrationPainter oldDelegate) =>
      oldDelegate.type != type;
}

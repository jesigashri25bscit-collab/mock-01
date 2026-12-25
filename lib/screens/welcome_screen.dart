import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/preserva_brand.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  static const String routeName = '/welcome';

  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.forestGreenDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Heritage food preservation background photograph
          Image.asset(
            'assets/images/welcome_heritage_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(color: AppColors.forestGreen),
              child: CustomPaint(
                painter: ArchivalBackdropPainter(
                  lineColor: AppColors.antiqueGold,
                ),
              ),
            ),
          ),

          // Atmospheric Forest Green gradient overlay for crisp legibility
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0.0, 0.35, 0.65, 1.0],
                colors: <Color>[
                  Color(0xD90F2820), // Deep Forest Green (85%)
                  Color(0x99173D32), // Forest Green (60%)
                  Color(0xB8173D32), // Forest Green (72%)
                  Color(0xF20F2820), // Deep Forest Green (95%)
                ],
              ),
            ),
          ),

          // Subtle antique-gold double-line archival border frame
          const IgnorePointer(
            child: CustomPaint(
              painter: _EditorialFramePainter(),
            ),
          ),

          // Foreground content
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xxl,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - AppSpacing.xxl * 2)
                          .clamp(0.0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Top edition kicker
                        const Text(
                          'FOOD HERITAGE ARCHIVE · VOL. I',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.6,
                            color: AppColors.antiqueGold,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        // Center Preserva branding over moody vignette
                        Column(
                          children: <Widget>[
                            const PreservaLogo(
                              emblemSize: 128,
                              fontSize: 38,
                              inverted: true,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const SizedBox(
                              width: 148,
                              child: ArchivalRule(color: AppColors.antiqueGold),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Text(
                                'Discover time-honored fermentation, curing, drying, and cellar methods — and preserve your own family traditions.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.warmIvory
                                      .withValues(alpha: 0.92),
                                  height: 1.6,
                                  shadows: const <Shadow>[
                                    Shadow(
                                      color: Color(0x99000000),
                                      blurRadius: 8,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        // Primary and secondary actions
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(RegisterScreen.routeName);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.antiqueGold,
                                foregroundColor: AppColors.forestGreenDeep,
                                minimumSize: const Size.fromHeight(54),
                                elevation: 2,
                                shadowColor: const Color(0x66000000),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                textStyle: AppTextStyles.labelLarge.copyWith(
                                  letterSpacing: 1.2,
                                ),
                              ),
                              child: const Text('GET STARTED'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton(
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(LoginScreen.routeName);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.warmIvory,
                                backgroundColor:
                                    AppColors.forestGreen.withValues(alpha: 0.45),
                                minimumSize: const Size.fromHeight(54),
                                side: BorderSide(
                                  color:
                                      AppColors.cream.withValues(alpha: 0.78),
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                textStyle: AppTextStyles.labelLarge.copyWith(
                                  letterSpacing: 0.9,
                                ),
                              ),
                              child: const Text('ALREADY HAVE AN ACCOUNT'),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.terracotta,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Flexible(
                                  child: Text(
                                    'OFFLINE-FIRST · PRIVATE COLLECTION',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.cream
                                          .withValues(alpha: 0.75),
                                      fontSize: 9.5,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialFramePainter extends CustomPainter {
  const _EditorialFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const double inset = 14;
    if (size.width <= inset * 2 || size.height <= inset * 2) {
      return;
    }
    final Paint paint = Paint()
      ..color = AppColors.antiqueGold.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          inset,
          inset,
          size.width - inset * 2,
          size.height - inset * 2,
        ),
        const Radius.circular(8),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _EditorialFramePainter oldDelegate) => false;
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/preserva_brand.dart';
import 'main_shell_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = '/splash';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Duration _entranceDuration = Duration(milliseconds: 1100);
  static const Duration _minDisplayDuration = Duration(milliseconds: 2200);
  static const Duration _loaderDuration = Duration(milliseconds: 1800);

  late final AnimationController _entranceController;
  late final AnimationController _loaderController;
  late final Animation<double> _emblemFade;
  late final Animation<double> _emblemScale;
  late final Animation<double> _ruleScale;
  late final Animation<double> _footerFade;
  late final Animation<Offset> _emblemSlide;

  bool _minimumDelayElapsed = false;
  bool _hasNavigated = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration,
    );

    _loaderController = AnimationController(
      vsync: this,
      duration: _loaderDuration,
    )..repeat();

    _emblemFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _emblemScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _emblemSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _ruleScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.45, 0.90, curve: Curves.easeOutCubic),
    );
    _footerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.60, 1.0, curve: Curves.easeIn),
    );

    _entranceController.forward();

    _delayTimer = Timer(_minDisplayDuration, () {
      if (!mounted) {
        return;
      }
      _minimumDelayElapsed = true;
      _tryNavigate();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tryNavigate();
  }

  void _tryNavigate() {
    if (_hasNavigated || !_minimumDelayElapsed || !mounted) {
      return;
    }

    final AuthStatus status = context.read<AuthProvider>().status;
    if (status == AuthStatus.initializing) {
      return;
    }

    _hasNavigated = true;
    final Widget destination = status == AuthStatus.authenticated
        ? const MainShellScreen()
        : const WelcomeScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) =>
            destination,
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _entranceController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch AuthProvider so initialization completion triggers navigation.
    context.watch<AuthProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryNavigate());

    return Scaffold(
      backgroundColor: AppColors.forestGreen,
      body: CustomPaint(
        painter: const ArchivalBackdropPainter(lineColor: AppColors.antiqueGold),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Top archival edition header
                FadeTransition(
                  opacity: _footerFade,
                  child: const Text(
                    'FOOD HERITAGE ARCHIVE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.8,
                      color: AppColors.antiqueGold,
                    ),
                  ),
                ),

                // Centerpiece logo, wordmark, tagline & expanding gold rule
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FadeTransition(
                      opacity: _emblemFade,
                      child: SlideTransition(
                        position: _emblemSlide,
                        child: ScaleTransition(
                          scale: _emblemScale,
                          child: const PreservaLogo(
                            emblemSize: 148,
                            fontSize: 38,
                            inverted: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizeTransition(
                      sizeFactor: _ruleScale,
                      axis: Axis.horizontal,
                      child: const SizedBox(
                        width: 148,
                        child: ArchivalRule(color: AppColors.antiqueGold),
                      ),
                    ),
                  ],
                ),

                // Smooth loading bar & subtle status kicker
                FadeTransition(
                  opacity: _footerFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: 180,
                        child: _ArchivalLoadingBar(
                          controller: _loaderController,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                          Text(
                            'PREPARING ARCHIVE',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.cream.withValues(alpha: 0.78),
                              fontSize: 9.5,
                              letterSpacing: 2.0,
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
      ),
    );
  }
}

/// Delicate antique-gold shimmer loading bar designed for the Preserva splash.
class _ArchivalLoadingBar extends StatelessWidget {
  const _ArchivalLoadingBar({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, _) {
          final double progress = Curves.easeInOut.transform(controller.value);
          return FractionallySizedBox(
            alignment: Alignment(-1.0 + progress * 2.0, 0),
            widthFactor: 0.38,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                gradient: const LinearGradient(
                  colors: <Color>[
                    AppColors.terracotta,
                    AppColors.antiqueGold,
                    AppColors.warmIvory,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';

export '../utils/entry_utils.dart' show getMethodColor;

/// Core brand palette for **Preserva** — an artisanal food heritage archive.
///
/// Built strictly around five signature pigments:
/// - Forest Green (`#173D32`): archival anchor, primary ink, mastheads
/// - Warm Ivory (`#F8F5EC`): cotton-paper light canvas & inverted text
/// - Cream (`#E9DFC7`): tinted folio surfaces, subtle rules, soft badges
/// - Terracotta (`#C56D48`): earthenware warmth, primary accents, active cues
/// - Antique Gold (`#D6AE64`): brass seal, fine rules, heritage & safety marks
class AppColors {
  const AppColors._();

  // Signature brand pigments
  static const Color forestGreen = Color(0xFF173D32);
  static const Color forestGreenDeep = Color(0xFF0F2820);
  static const Color forestGreenSoft = Color(0xFF214F42);
  static const Color warmIvory = Color(0xFFF8F5EC);
  static const Color cream = Color(0xFFE9DFC7);
  static const Color terracotta = Color(0xFFC56D48);
  static const Color terracottaDark = Color(0xFF9C4E2E);
  static const Color antiqueGold = Color(0xFFD6AE64);
  static const Color antiqueGoldMuted = Color(0xFFB38D48);

  // Tonal ink & border derivations from the five core colors
  static const Color inkPrimary = Color(0xFF173D32);
  static const Color inkMuted = Color(0xFF4A6258);
  static const Color inkOnDark = Color(0xFFF8F5EC);
  static const Color inkMutedOnDark = Color(0xFFD9CFAF);
  static const Color borderLight = Color(0xFFD7CAAF);
  static const Color borderDark = Color(0xFF2E5C4E);
  static const Color cardLight = Color(0xFFFDFBF5);
  static const Color cardDark = Color(0xFF173D32);
  static const Color danger = Color(0xFFA63A2B);
  static const Color dangerLight = Color(0xFFE8826F);

  // Backwards-compatible aliases used across existing widgets
  static const Color parchment = warmIvory;
  static const Color cardSurface = cardLight;
  static const Color charcoal = forestGreenDeep;
  static const Color charcoalCard = cardDark;
  static const Color mutedText = inkMuted;
  static const Color mutedTextDark = inkMutedOnDark;
  static const Color sage = forestGreenSoft;
  static const Color amber = antiqueGold;
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;
}

class AppTextStyles {
  const AppTextStyles._();

  /// Classical editorial serif stack (works offline on Android, Web, Desktop).
  static const String displayFontFamily = 'Georgia';
  static const List<String> displayFontFallback = <String>[
    'Times New Roman',
    'serif',
  ];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    height: 1.12,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    height: 1.18,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 25,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
    height: 1.22,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.1,
    height: 1.28,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.32,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.38,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.35,
    height: 1.38,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.55,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.52,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.7,
    height: 1.25,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
    height: 1.25,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    height: 1.25,
  );

  /// Small uppercase archival kicker style (e.g. `PRESERVATION ARCHIVE`).
  static const TextStyle kicker = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.2,
    height: 1.3,
  );
}

class AppTheme {
  const AppTheme._();

  static final ThemeData lightTheme = _build(Brightness.light);
  static final ThemeData darkTheme = _build(Brightness.dark);
  static ThemeData get theme => lightTheme;

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color background =
        isDark ? AppColors.forestGreenDeep : AppColors.warmIvory;
    final Color surface = isDark ? AppColors.cardDark : AppColors.cardLight;
    final Color surfaceMuted =
        isDark ? AppColors.forestGreenSoft : AppColors.cream;
    final Color text = isDark ? AppColors.inkOnDark : AppColors.inkPrimary;
    final Color muted =
        isDark ? AppColors.inkMutedOnDark : AppColors.inkMuted;
    final Color border = isDark ? AppColors.borderDark : AppColors.borderLight;

    final Color primary = isDark ? AppColors.antiqueGold : AppColors.forestGreen;
    final Color onPrimary =
        isDark ? AppColors.forestGreenDeep : AppColors.warmIvory;
    final Color secondary = AppColors.terracotta;
    final Color onSecondary = AppColors.warmIvory;
    final Color tertiary =
        isDark ? AppColors.antiqueGold : AppColors.antiqueGoldMuted;

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.forestGreen,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer:
          isDark ? AppColors.forestGreenSoft : AppColors.cream,
      onPrimaryContainer:
          isDark ? AppColors.warmIvory : AppColors.forestGreen,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: isDark
          ? const Color(0xFF4A2B1F)
          : const Color(0xFFF3DDD2),
      onSecondaryContainer: isDark
          ? const Color(0xFFF7D9C9)
          : AppColors.terracottaDark,
      tertiary: tertiary,
      onTertiary: AppColors.forestGreenDeep,
      tertiaryContainer: isDark
          ? const Color(0xFF3E331B)
          : const Color(0xFFF4E6C3),
      onTertiaryContainer: isDark
          ? AppColors.antiqueGold
          : const Color(0xFF5A4212),
      error: isDark ? AppColors.dangerLight : AppColors.danger,
      onError: isDark ? AppColors.forestGreenDeep : AppColors.warmIvory,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: surfaceMuted,
      onSurfaceVariant: muted,
      outline: isDark ? AppColors.antiqueGold.withValues(alpha: 0.45) : AppColors.forestGreen.withValues(alpha: 0.35),
      outlineVariant: border,
      surfaceTint: Colors.transparent,
      inverseSurface: isDark ? AppColors.cream : AppColors.forestGreen,
      onInverseSurface: isDark ? AppColors.forestGreenDeep : AppColors.warmIvory,
    );

    final TextTheme textTheme = const TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      displayMedium: AppTextStyles.displayMedium,
      displaySmall: AppTextStyles.displaySmall,
      headlineLarge: AppTextStyles.headlineLarge,
      headlineMedium: AppTextStyles.headlineMedium,
      headlineSmall: AppTextStyles.headlineSmall,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      titleSmall: AppTextStyles.titleSmall,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      labelLarge: AppTextStyles.labelLarge,
      labelMedium: AppTextStyles.labelMedium,
      labelSmall: AppTextStyles.labelSmall,
    ).apply(bodyColor: text, displayColor: text, decorationColor: text);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: border,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: onPrimary,
        displayColor: onPrimary,
        decorationColor: onPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.forestGreenDeep : AppColors.forestGreen,
        foregroundColor: AppColors.warmIvory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.antiqueGold),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(
          color: AppColors.warmIvory,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
          foregroundColor:
              isDark ? AppColors.forestGreenDeep : AppColors.warmIvory,
          disabledBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTextStyles.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.warmIvory,
          elevation: 0,
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTextStyles.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
          disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTextStyles.labelLarge,
          side: BorderSide(
            color: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
            width: 1.25,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.antiqueGold : AppColors.terracotta,
          disabledForegroundColor: colorScheme.onSurface.withValues(alpha: 0.38),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          textStyle: AppTextStyles.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.terracotta,
        foregroundColor: AppColors.warmIvory,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.antiqueGold, width: 1.2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceMuted,
        selectedColor: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
        secondarySelectedColor: AppColors.terracotta,
        disabledColor: surfaceMuted.withValues(alpha: 0.5),
        side: BorderSide(color: border),
        labelStyle: AppTextStyles.labelSmall.copyWith(
          color: text,
          letterSpacing: 0.5,
        ),
        secondaryLabelStyle: AppTextStyles.labelSmall.copyWith(
          color: onPrimary,
          letterSpacing: 0.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        checkmarkColor: onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? AppColors.antiqueGold : AppColors.forestGreen;
            }
            return surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? AppColors.forestGreenDeep : AppColors.warmIvory;
            }
            return text;
          }),
          side: WidgetStateProperty.all(BorderSide(color: border)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          textStyle: WidgetStateProperty.all(AppTextStyles.labelMedium),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(color: muted),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: muted.withValues(alpha: 0.75),
        ),
        prefixIconColor: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
        suffixIconColor: muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(
            color: isDark ? AppColors.antiqueGold : AppColors.terracotta,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colorScheme.error, width: 1.8),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.headlineSmall.copyWith(color: text),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(color: muted),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: AppColors.antiqueGold.withValues(alpha: 0.5)),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: isDark ? AppColors.antiqueGold : AppColors.forestGreen,
        unselectedItemColor: muted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? AppColors.antiqueGold : AppColors.terracotta,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.cream : AppColors.forestGreen,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? AppColors.forestGreenDeep : AppColors.warmIvory,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: AppColors.antiqueGold.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MethodBadge extends StatelessWidget {
  const MethodBadge({
    super.key,
    required this.method,
    this.outlined = false,
  });

  final String method;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final Color background = getMethodColor(method);
    final Color foreground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? AppColors.warmIvory
            : AppColors.forestGreenDeep;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: outlined
              ? background
              : AppColors.antiqueGold.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: outlined ? background : foreground.withValues(alpha: 0.85),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            method.toUpperCase(),
            style: AppTextStyles.labelSmall.copyWith(
              color: outlined ? background : foreground,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

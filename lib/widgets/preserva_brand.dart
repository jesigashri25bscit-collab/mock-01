import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean, memorable **Preserva** logo mark: a traditional glass food
/// preservation jar with a single botanical leaf resting inside.
class PreservaEmblem extends StatelessWidget {
  const PreservaEmblem({
    super.key,
    this.size = 96,
    this.inverted = false,
  });

  final double size;

  /// When `true`, renders light Warm Ivory jar lines for dark Forest Green
  /// backgrounds. When `false`, renders Forest Green lines for light ivory
  /// backgrounds.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PreservaJarPainter(inverted: inverted),
      ),
    );
  }
}

class _PreservaJarPainter extends CustomPainter {
  const _PreservaJarPainter({required this.inverted});

  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double strokeW = math.max(1.6, w * 0.036);

    final Color lineColor =
        inverted ? AppColors.warmIvory : AppColors.forestGreen;
    final Color leafColor =
        inverted ? AppColors.antiqueGold : AppColors.forestGreen;
    final Color lidColor =
        inverted ? AppColors.antiqueGold : AppColors.terracotta;
    final Color accentColor =
        inverted ? AppColors.cream : AppColors.antiqueGold;

    // Optional soft circular frame for crisp silhouette at small sizes
    canvas.drawCircle(
      Offset(cx, h / 2),
      math.min(w, h) * 0.46,
      Paint()
        ..color = (inverted ? AppColors.antiqueGold : AppColors.cream)
            .withValues(alpha: inverted ? 0.14 : 0.72)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(cx, h / 2),
      math.min(w, h) * 0.46,
      Paint()
        ..color = accentColor.withValues(alpha: inverted ? 0.55 : 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.018),
    );

    // Traditional wide-mouth preservation jar geometry
    final double jarHalfW = w * 0.21;
    final double neckHalfW = w * 0.14;
    final double lidTop = h * 0.21;
    final double neckY = h * 0.28;
    final double shoulderY = h * 0.36;
    final double bodyBottom = h * 0.79;
    final double cornerR = w * 0.08;

    // Lid band
    final RRect lidRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        cx - neckHalfW * 1.15,
        lidTop,
        cx + neckHalfW * 1.15,
        neckY,
      ),
      Radius.circular(w * 0.025),
    );
    canvas.drawRRect(lidRect, Paint()..color = lidColor);

    // Glass jar body path
    final Path jarPath = Path()
      ..moveTo(cx - neckHalfW, neckY + strokeW * 0.3)
      ..lineTo(cx + neckHalfW, neckY + strokeW * 0.3)
      ..quadraticBezierTo(
        cx + jarHalfW,
        shoulderY - h * 0.01,
        cx + jarHalfW,
        shoulderY + h * 0.05,
      )
      ..lineTo(cx + jarHalfW, bodyBottom - cornerR)
      ..quadraticBezierTo(
        cx + jarHalfW,
        bodyBottom,
        cx + jarHalfW - cornerR,
        bodyBottom,
      )
      ..lineTo(cx - jarHalfW + cornerR, bodyBottom)
      ..quadraticBezierTo(
        cx - jarHalfW,
        bodyBottom,
        cx - jarHalfW,
        bodyBottom - cornerR,
      )
      ..lineTo(cx - jarHalfW, shoulderY + h * 0.05)
      ..quadraticBezierTo(
        cx - jarHalfW,
        shoulderY - h * 0.01,
        cx - neckHalfW,
        neckY + strokeW * 0.3,
      )
      ..close();

    // Subtle ivory glass sheen fill inside jar
    canvas.drawPath(
      jarPath,
      Paint()
        ..color = (inverted ? AppColors.warmIvory : AppColors.warmIvory)
            .withValues(alpha: inverted ? 0.07 : 0.92),
    );

    // Jar stroke outline
    canvas.drawPath(
      jarPath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Single botanical leaf centered inside the jar
    final Path leafPath = Path()
      ..moveTo(cx, h * 0.69)
      ..quadraticBezierTo(cx - w * 0.14, h * 0.56, cx, h * 0.42)
      ..quadraticBezierTo(cx + w * 0.14, h * 0.56, cx, h * 0.69)
      ..close();

    canvas.drawPath(
      leafPath,
      Paint()..color = leafColor,
    );

    // Central leaf vein & delicate stem
    final Paint veinPaint = Paint()
      ..color = inverted ? AppColors.forestGreenDeep : AppColors.warmIvory
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.018)
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(cx, h * 0.72),
      Offset(cx, h * 0.46),
      veinPaint,
    );
    canvas.drawLine(
      Offset(cx, h * 0.57),
      Offset(cx - w * 0.045, h * 0.53),
      veinPaint,
    );
    canvas.drawLine(
      Offset(cx, h * 0.61),
      Offset(cx + w * 0.045, h * 0.57),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PreservaJarPainter oldDelegate) {
    return oldDelegate.inverted != inverted;
  }
}

/// Complete **Preserva** logo lockup combining the jar-and-leaf mark,
/// `PRESERVA` wordmark, and `THE ART OF PRESERVING HERITAGE` tagline.
class PreservaLogo extends StatelessWidget {
  const PreservaLogo({
    super.key,
    this.emblemSize = 72,
    this.fontSize = 28,
    this.horizontal = false,
    this.inverted = false,
    this.showTagline = true,
  });

  final double emblemSize;
  final double fontSize;
  final bool horizontal;
  final bool inverted;
  final bool showTagline;

  static const String brandName = 'PRESERVA';
  static const String taglineText = 'THE ART OF PRESERVING HERITAGE';

  @override
  Widget build(BuildContext context) {
    final Color titleColor =
        inverted ? AppColors.warmIvory : AppColors.forestGreen;
    final Color taglineColor =
        inverted ? AppColors.antiqueGold : AppColors.terracotta;

    final Widget textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          horizontal ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          brandName,
          textAlign: horizontal ? TextAlign.left : TextAlign.center,
          style: AppTextStyles.displayLarge.copyWith(
            fontSize: fontSize,
            letterSpacing: fontSize * 0.16,
            color: titleColor,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        if (showTagline) ...<Widget>[
          SizedBox(height: horizontal ? 3 : AppSpacing.xs),
          Text(
            taglineText,
            textAlign: horizontal ? TextAlign.left : TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.kicker.copyWith(
              color: taglineColor,
              fontSize: horizontal ? 8.5 : 10,
              letterSpacing: horizontal ? 1.3 : 1.9,
            ),
          ),
        ],
      ],
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PreservaEmblem(size: emblemSize, inverted: inverted),
          const SizedBox(width: AppSpacing.md),
          Flexible(child: textBlock),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        PreservaEmblem(size: emblemSize, inverted: inverted),
        const SizedBox(height: AppSpacing.md),
        textBlock,
      ],
    );
  }
}

/// Editorial brand wordmark with serif display lettering, an antique gold
/// hairline ornament, and default Preserva heritage tagline.
class PreservaWordmark extends StatelessWidget {
  const PreservaWordmark({
    super.key,
    this.fontSize = 36,
    this.color,
    this.showTagline = true,
    this.tagline = PreservaLogo.taglineText,
    this.taglineColor,
  });

  final double fontSize;
  final Color? color;
  final bool showTagline;
  final String tagline;
  final Color? taglineColor;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        color ?? Theme.of(context).colorScheme.primary;
    final Color subColor = taglineColor ?? AppColors.antiqueGold;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          PreservaLogo.brandName,
          textAlign: TextAlign.center,
          style: AppTextStyles.displayLarge.copyWith(
            fontSize: fontSize,
            letterSpacing: fontSize * 0.14,
            color: primaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const SizedBox(
          width: 140,
          child: ArchivalRule(color: AppColors.antiqueGold),
        ),
        if (showTagline) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            tagline,
            textAlign: TextAlign.center,
            style: AppTextStyles.kicker.copyWith(
              color: subColor,
              fontSize: 10,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ],
    );
  }
}

/// Thin horizontal rule with a centered diamond ornament.
class ArchivalRule extends StatelessWidget {
  const ArchivalRule({
    super.key,
    this.color = AppColors.antiqueGold,
    this.thickness = 1,
    this.diamondSize = 6,
  });

  final Color color;
  final double thickness;
  final double diamondSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Container(
            height: thickness,
            color: color.withValues(alpha: 0.65),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: diamondSize,
              height: diamondSize,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: thickness,
            color: color.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}

/// Small uppercase archival stamp label.
class ArchivalKicker extends StatelessWidget {
  const ArchivalKicker({
    super.key,
    required this.text,
    this.color,
  });

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.kicker.copyWith(
        color: color ?? AppColors.terracotta,
      ),
    );
  }
}

/// Subtle ornamental frame backdrop painter for the Welcome cover.
class ArchivalBackdropPainter extends CustomPainter {
  const ArchivalBackdropPainter({
    this.lineColor = AppColors.antiqueGold,
  });

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint ringPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final Offset topCenter = Offset(size.width * 0.5, size.height * 0.30);
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(topCenter, 100.0 * i, ringPaint);
    }

    const double inset = 16;
    final Paint framePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    if (size.width > inset * 2 && size.height > inset * 2) {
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
        framePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ArchivalBackdropPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

import 'dart:math' as math;

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';

/// Ikon identitas resmi RawatRutin — Konsep A ("Cycle & Care Check").
/// Dirender dengan vektor murni agar tajam pada ukuran berapa pun tanpa beban aset bitmap.
class RawatLogoMark extends StatelessWidget {
  const RawatLogoMark({
    super.key,
    this.size = 38,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = size * 0.24;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: isDark
              ? null
              : const LinearGradient(
                  begin: Alignment(-0.8, -0.9),
                  end: Alignment(0.8, 0.9),
                  colors: [
                    Color(0xFF1E293B),
                    AppColors.lightPrimaryCta,
                    Color(0xFF082F49),
                  ],
                  stops: [0.0, 0.65, 1.0],
                ),
          color: isDark ? AppColors.darkSurface : null,
          border: isDark
              ? Border.all(color: AppColors.darkBorder, width: 1.2)
              : null,
        ),
        child: CustomPaint(
          painter: _RawatLogoPainter(isDark: isDark),
        ),
      ),
    );
  }
}

class _RawatLogoPainter extends CustomPainter {
  const _RawatLogoPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 512.0;
    final center = Offset(size.width / 2, size.height / 2);
    final ringRadius = 148.0 * s;
    final ringStroke = 36.0 * s;
    final ringRect = Rect.fromCircle(center: center, radius: ringRadius);

    // 1. Alur lingkaran dasar (Gauge Track)
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke
      ..color = isDark ? const Color(0xFF2D333F) : const Color(0xFF1E293B);
    canvas.drawCircle(center, ringRadius, trackPaint);

    // 2. Busur aktif kondisi rutin (+25° searah jarum jam sejauh 270° menuju -65°)
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          AppColors.darkPrimaryCta,
          AppColors.safeGreen,
        ],
      ).createShader(ringRect);
    canvas.drawArc(
      ringRect,
      25.0 * math.pi / 180.0,
      270.0 * math.pi / 180.0,
      false,
      arcPaint,
    );

    // 3. Tanda centang presisi (Care Checkmark)
    final checkPath = Path()
      ..moveTo(194.0 * s, 260.0 * s)
      ..lineTo(241.0 * s, 307.0 * s)
      ..lineTo(375.0 * s, 173.0 * s);
    final checkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40.0 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = isDark ? AppColors.darkTextPrimary : AppColors.lightOnPrimaryCta;
    canvas.drawPath(checkPath, checkPaint);

    // 4. Titik indikator aman di alur lingkaran (Spark Dot)
    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.safeGreen;
    canvas.drawCircle(Offset(404.0 * s, 256.0 * s), 18.0 * s, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _RawatLogoPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

@Preview(
  name: 'Rawat Logo Mark - Light',
  group: 'Core Widgets',
  size: Size(260, 120),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Rawat Logo Mark - Dark',
  group: 'Core Widgets',
  size: Size(260, 120),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
Widget rawatLogoMarkPreview() {
  return const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      RawatLogoMark(size: 72),
      SizedBox(width: AppSpacing.md),
      RawatLogoMark(size: 48),
      SizedBox(width: AppSpacing.md),
      RawatLogoMark(size: 32),
    ],
  );
}

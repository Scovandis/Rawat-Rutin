import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';

class HealthProgressBar extends StatelessWidget {
  const HealthProgressBar({
    required this.ratio,
    super.key,
    this.height = 8,
  });

  /// Nilai kesehatan antara 0.0 (waktunya servis) hingga 1.0 (100% baru dirawat).
  final double ratio;
  final double height;

  Color _resolveBarColor() {
    final clamped = ratio.clamp(0.0, 1.0);
    if (clamped <= 0.20) {
      return AppColors.criticalRed;
    }
    if (clamped <= 0.45) {
      return AppColors.soonAmber;
    }
    return AppColors.safeGreen;
  }

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.lightSurfaceSubtle;

    return Semantics(
      label: context.l10n.healthSemantics((clamped * 100).round()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: SizedBox(
          height: height,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: clamped, end: clamped),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return LinearProgressIndicator(
                value: animatedValue,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation<Color>(_resolveBarColor()),
                minHeight: height,
              );
            },
          ),
        ),
      ),
    );
  }
}

@Preview(
  name: 'Health Bars - Light',
  group: 'Core Widgets',
  size: Size(360, 140),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Health Bars - Dark',
  group: 'Core Widgets',
  size: Size(360, 140),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
Widget healthProgressBarPreview() {
  return const Padding(
    padding: EdgeInsets.all(AppSpacing.md),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HealthProgressBar(ratio: 0.82),
        SizedBox(height: AppSpacing.sm),
        HealthProgressBar(ratio: 0.38),
        SizedBox(height: AppSpacing.sm),
        HealthProgressBar(ratio: 0.12),
      ],
    ),
  );
}

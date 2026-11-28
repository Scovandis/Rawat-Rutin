import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';

/// Badge kondisi perawatan yang mematuhi WCAG 2.1 AA (warna + ikon + teks status).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.ratio,
    super.key,
    this.isOverdue = false,
  });

  final double ratio;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percent = (ratio.clamp(0.0, 1.0) * 100).round();

    final (
      Color bg,
      Color fg,
      Color border,
      IconData icon,
      String statusWord,
    ) = switch ((isOverdue, ratio <= 0.20, ratio <= 0.45)) {
      (true, _, _) || (_, true, _) => (
          isDark ? AppColors.criticalRedDarkBg : AppColors.criticalRedBg,
          isDark ? AppColors.criticalRedDarkText : AppColors.criticalRedText,
          AppColors.criticalRed.withValues(alpha: 0.35),
          Icons.error_outline_rounded,
          isOverdue ? l10n.statusOverdue : l10n.statusCritical,
        ),
      (_, _, true) => (
          isDark ? AppColors.soonAmberDarkBg : AppColors.soonAmberBg,
          isDark ? AppColors.soonAmberDarkText : AppColors.soonAmberText,
          AppColors.soonAmber.withValues(alpha: 0.40),
          Icons.schedule_rounded,
          l10n.statusSoon,
        ),
      _ => (
          isDark ? AppColors.safeGreenDarkBg : AppColors.safeGreenBg,
          isDark ? AppColors.safeGreenDarkText : AppColors.safeGreenText,
          AppColors.safeGreen.withValues(alpha: 0.35),
          Icons.check_circle_outline_rounded,
          l10n.statusSafe,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$percent% • $statusWord',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(
  name: 'Status Badges - Light',
  group: 'Core Widgets',
  size: Size(380, 100),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Status Badges - Dark',
  group: 'Core Widgets',
  size: Size(380, 100),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
Widget statusBadgePreview() {
  return const Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    alignment: WrapAlignment.center,
    children: [
      StatusBadge(ratio: 0.77),
      StatusBadge(ratio: 0.38),
      StatusBadge(ratio: 0.08),
      StatusBadge(ratio: 0, isOverdue: true),
    ],
  );
}

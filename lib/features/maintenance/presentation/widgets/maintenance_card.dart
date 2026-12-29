import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/core/widgets/health_progress_bar.dart';
import 'package:rawat/core/widgets/status_badge.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

class MaintenanceCard extends StatelessWidget {
  const MaintenanceCard({
    required this.item,
    required this.referenceDate,
    required this.onTapCard,
    required this.onCompleteToday,
    super.key,
    this.onUpdateMeter,
    this.isBusy = false,
  });

  final MaintenanceItem item;
  final DateTime referenceDate;
  final VoidCallback onTapCard;
  final VoidCallback onCompleteToday;
  final VoidCallback? onUpdateMeter;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ratio = item.healthRatio(referenceDate);
    final overdue = item.isOverdue(referenceDate);
    final level = item.healthLevel(referenceDate);
    final isUrgent = level != HealthLevel.safe;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapCard,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Baris Metadata Fleksibel (Adaptif terhadap layar sempit 320dp + font 1.5x)
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScaler = MediaQuery.textScalerOf(context);
                  final isCompact =
                      constraints.maxWidth < 290 ||
                      (textScaler.scale(12) / 12) >= 1.35;

                  final metaPills = <Widget>[
                    _MetaPill(text: item.category.localizedLabel(l10n)),
                    _MetaPill(
                      text: RawatFormatters.localizedIntervalChip(item, l10n),
                      outlined: true,
                    ),
                    if (item.scope == MaintenanceScope.household &&
                        item.assigneeName != null &&
                        item.assigneeName!.trim().isNotEmpty)
                      _MetaPill(
                        icon: Icons.home_outlined,
                        text: item.assigneeName!.trim(),
                        outlined: true,
                      ),
                  ];

                  if (isCompact) {
                    return Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(ratio: ratio, isOverdue: overdue),
                        ...metaPills,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: metaPills,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(ratio: ratio, isOverdue: overdue),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),

              // 2. Judul Barang + Chevron Indikator Detail
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // 3. Visual Health Bar
              HealthProgressBar(ratio: ratio),
              const SizedBox(height: AppSpacing.xs),

              // 4. Baris Sisa Hari/Angka & Target Berikutnya (Elastis di layar sempit / font besar)
              Builder(
                builder: (context) {
                  final scaledFactor =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final primaryLabel = Text(
                    RawatFormatters.localizedRemainingPrimary(
                      item,
                      referenceDate,
                      l10n,
                    ),
                    maxLines: scaledFactor >= 1.35 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: overdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurface,
                    ),
                  );
                  final secondaryLabel = Text(
                    RawatFormatters.localizedTargetSecondary(item, l10n),
                    maxLines: scaledFactor >= 1.35 ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.62,
                      ),
                      fontWeight: FontWeight.w500,
                    ),
                  );
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 300 || scaledFactor >= 1.35) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            primaryLabel,
                            const SizedBox(height: 2),
                            secondaryLabel,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: primaryLabel),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: DefaultTextStyle.merge(
                              textAlign: TextAlign.end,
                              child: secondaryLabel,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),

              // 5. Tombol Aksi Adaptif (/designer 60-30-10 & Anti-Overflow LayoutBuilder)
              _AdaptiveActionButtons(
                isUrgent: isUrgent,
                isBusy: isBusy,
                isUsageBased: item.triggerType == TriggerType.usage,
                completeLabel: l10n.completeTodayButton,
                meterButtonLabel:
                    '${RawatFormatters.number(item.currentMeter, localeName: l10n.localeName)} ${RawatFormatters.unitForItem(item, l10n)}',
                onCompleteToday: onCompleteToday,
                onUpdateMeter: onUpdateMeter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.text,
    this.icon,
    this.outlined = false,
  });

  final String text;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = outlined
        ? Colors.transparent
        : (isDark
              ? theme.colorScheme.onSurface.withValues(alpha: 0.08)
              : const Color(0xFFF1F5F9));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: outlined
            ? Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.7),
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Tooltip(
              message: text,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdaptiveActionButtons extends StatelessWidget {
  const _AdaptiveActionButtons({
    required this.isUrgent,
    required this.isBusy,
    required this.isUsageBased,
    required this.completeLabel,
    required this.meterButtonLabel,
    required this.onCompleteToday,
    this.onUpdateMeter,
  });

  final bool isUrgent;
  final bool isBusy;
  final bool isUsageBased;
  final String completeLabel;
  final String meterButtonLabel;
  final VoidCallback onCompleteToday;
  final VoidCallback? onUpdateMeter;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scaledFactor = textScaler.scale(14) / 14;

    const compactButtonStyle = ButtonStyle(
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
    );

    final Widget completeButton = isUrgent
        ? FilledButton.icon(
            style: compactButtonStyle,
            onPressed: isBusy ? null : onCompleteToday,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: Text(
              completeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )
        : OutlinedButton.icon(
            style: compactButtonStyle,
            onPressed: isBusy ? null : onCompleteToday,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: Text(
              completeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );

    if (!isUsageBased || onUpdateMeter == null) {
      return SizedBox(width: double.infinity, child: completeButton);
    }

    final Widget meterButton = OutlinedButton.icon(
      style: compactButtonStyle,
      onPressed: isBusy ? null : onUpdateMeter,
      icon: const Icon(Icons.speed_rounded, size: 17),
      label: Text(
        meterButtonLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final shouldStackVertically =
            constraints.maxWidth < 310 || scaledFactor >= 1.30;
        if (shouldStackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              completeButton,
              const SizedBox(height: AppSpacing.xs),
              meterButton,
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 11, child: completeButton),
            const SizedBox(width: AppSpacing.xs),
            Expanded(flex: 9, child: meterButton),
          ],
        );
      },
    );
  }
}

void _previewNoop() {}

final DateTime _previewDate = DateTime(2026, 11, 25);

@Preview(
  name: 'Maintenance Cards (Urgent vs Safe) - Light',
  group: 'Maintenance Widgets',
  size: Size(390, 470),
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Maintenance Cards (Urgent vs Safe) - Dark',
  group: 'Maintenance Widgets',
  size: Size(390, 470),
  brightness: Brightness.dark,
  wrapper: rawatPreviewHost,
)
@Preview(
  name: 'Maintenance Card Stress Test (320dp + 1.4x Font)',
  group: 'Responsive Audit',
  size: Size(320, 560),
  textScaleFactor: 1.4,
  brightness: Brightness.light,
  wrapper: rawatPreviewHost,
)
Widget maintenanceCardsPreview() {
  final filterRo = MaintenanceItem(
    id: 'p1',
    name: 'Ganti Filter Air RO Dapur',
    category: MaintenanceCategory.homeElectronics,
    scope: MaintenanceScope.household,
    assigneeName: 'Istri',
    triggerType: TriggerType.usage,
    intervalValue: 1000,
    unitLabel: 'liter',
    lastCompletedAt: DateTime(2026, 10, 20),
    lastCompletedMeter: 4000,
    currentMeter: 4620,
  );

  final tokenListrik = MaintenanceItem(
    id: 'p2',
    name: 'Isi Token Listrik Utama',
    category: MaintenanceCategory.homeElectronics,
    scope: MaintenanceScope.household,
    assigneeName: 'Andri',
    triggerType: TriggerType.time,
    intervalValue: 30,
    unitLabel: 'hari',
    lastCompletedAt: DateTime(2026, 11, 18),
  );

  return SingleChildScrollView(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      children: [
        MaintenanceCard(
          item: filterRo,
          referenceDate: _previewDate,
          onTapCard: _previewNoop,
          onCompleteToday: _previewNoop,
          onUpdateMeter: _previewNoop,
        ),
        const SizedBox(height: AppSpacing.sm),
        MaintenanceCard(
          item: tokenListrik,
          referenceDate: _previewDate,
          onTapCard: _previewNoop,
          onCompleteToday: _previewNoop,
        ),
      ],
    ),
  );
}

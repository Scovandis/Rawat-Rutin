import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/core/widgets/health_progress_bar.dart';
import 'package:rawat/core/widgets/status_badge.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/features/maintenance/presentation/widgets/maintenance_sheets.dart';

class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({
    required this.itemId,
    required this.onEditItem,
    required this.onDeleted,
    super.key,
    this.onOpenAssetDetail,
  });

  final String itemId;
  final ValueChanged<MaintenanceItem> onEditItem;
  final VoidCallback onDeleted;
  final ValueChanged<String>? onOpenAssetDetail;

  Future<void> _copyItemSpecs(
    BuildContext context,
    MaintenanceItem item,
    AssetIdentity? asset,
  ) async {
    final l10n = context.l10n;
    final lines = <String>[];
    if (asset != null) {
      final warrantyStr = asset.warrantyExpiresAt != null
          ? RawatFormatters.shortDate(
              asset.warrantyExpiresAt!,
              localeName: l10n.localeName,
            )
          : null;
      lines.add(
        asset.formatShareableSpecs(
          categoryLabel: asset.category.localizedLabel(l10n),
          brandLabel: l10n.assetBrandLabel,
          locationLabel: l10n.assetLocationLabel,
          serialLabel: l10n.assetSerialLabel,
          warrantyLabel: l10n.assetWarrantyDateLabel,
          formattedWarrantyDate: warrantyStr,
        ),
      );
      lines.add('- ${item.name}: ${item.techSpecNote}');
    } else {
      lines.add('*${item.name}* (${item.category.localizedLabel(l10n)})');
      if (item.techSpecNote.trim().isNotEmpty) {
        lines.add('- ${l10n.techSpecsCardTitle}: ${item.techSpecNote.trim()}');
      }
    }
    if (item.sparePartName != null && item.sparePartName!.trim().isNotEmpty) {
      lines.add(
        '- ${l10n.routineSparePartLabel(item.sparePartName!.trim())}',
      );
    }
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.specsCopiedToast)),
    );
  }

  Future<void> _recordServiceWithNote(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
  ) async {
    int? meterReading;
    if (item.triggerType == TriggerType.usage) {
      meterReading = await showUpdateMeterSheet(context, item: item);
      if (meterReading == null || !context.mounted) {
        return;
      }
    }

    final input = await showLogNoteSheet(context, itemName: item.name);
    if (input == null || !context.mounted) {
      return;
    }

    await ref.read(dashboardNotifierProvider.notifier).completeItemToday(
          item,
          meterReading: meterReading,
          note: input.note,
          costAmount: input.costAmount,
        );
  }

  Future<void> _snooze(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
    int days,
  ) async {
    final l10n = context.l10n;
    final err = await ref
        .read(dashboardNotifierProvider.notifier)
        .snoozeItem(item: item, days: days);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err?.localizedMessage(l10n) ?? l10n.snoozedMessage(days),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteDialogTitle),
        content: Text(l10n.deleteDialogBody(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final err =
        await ref.read(dashboardNotifierProvider.notifier).deleteItem(item.id);
    if (!context.mounted) {
      return;
    }
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.localizedMessage(l10n))),
      );
      return;
    }
    onDeleted();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detailAsync = ref.watch(itemDetailProvider(itemId));
    final theme = Theme.of(context);

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.detailFallbackTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.detailFallbackTitle)),
        body: EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.itemNotFoundTitle,
          description: localizedErrorMessage(err, l10n),
        ),
      ),
      data: (bundle) {
        final item = bundle.item;
        final now = bundle.referenceDate;
        final ratio = item.healthRatio(now);
        final isBusy = ref.watch(
          dashboardNotifierProvider.select(
            (s) => s.value?.busyItemIds.contains(item.id) ?? false,
          ),
        );
        final formattedLastDate = RawatFormatters.shortDate(
          item.lastCompletedAt,
          localeName: l10n.localeName,
        );
        final unit = RawatFormatters.unitForItem(item, l10n);

        return Scaffold(
          appBar: AppBar(
            title: Text(item.name),
            actions: [
              IconButton(
                tooltip: l10n.editItemTooltip,
                onPressed: isBusy ? null : () => onEditItem(item),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: l10n.deleteItemTooltip,
                onPressed: isBusy
                    ? null
                    : () => _confirmDelete(context, ref, item),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _recordServiceWithNote(context, ref, item),
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(l10n.recordServiceCta),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
              // 1. Kartu Ringkasan Kondisi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge(
                            ratio: ratio,
                            isOverdue: item.isOverdue(now),
                          ),
                          Chip(label: Text(item.category.localizedLabel(l10n))),
                          Chip(
                            label: Text(
                              RawatFormatters.localizedIntervalChip(item, l10n),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      HealthProgressBar(ratio: ratio, height: 10),
                      const SizedBox(height: AppSpacing.md),
                      _InfoRow(
                        label: l10n.cycleStatusLabel,
                        value: RawatFormatters.localizedRemainingPrimary(
                          item,
                          now,
                          l10n,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: l10n.lastServicedLabel,
                        value: item.triggerType == TriggerType.usage
                            ? '$formattedLastDate (${RawatFormatters.number(item.lastCompletedMeter, localeName: l10n.localeName)} $unit)'
                            : formattedLastDate,
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: l10n.nextTargetLabel,
                        value: RawatFormatters.localizedTargetSecondary(
                          item,
                          l10n,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (item.triggerType == TriggerType.time)
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            OutlinedButton.icon(
                              onPressed: isBusy
                                  ? null
                                  : () => _snooze(context, ref, item, 1),
                              icon: const Icon(Icons.snooze_rounded, size: 17),
                              label: Text(l10n.snooze1Day),
                            ),
                            OutlinedButton.icon(
                              onPressed: isBusy
                                  ? null
                                  : () => _snooze(context, ref, item, 3),
                              icon: const Icon(Icons.snooze_rounded, size: 17),
                              label: Text(l10n.snooze3Days),
                            ),
                          ],
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: isBusy
                              ? null
                              : () async {
                                  final nextMeter = await showUpdateMeterSheet(
                                    context,
                                    item: item,
                                  );
                                  if (nextMeter == null || !context.mounted) {
                                    return;
                                  }
                                  final err = await ref
                                      .read(dashboardNotifierProvider.notifier)
                                      .updateMeter(
                                        item: item,
                                        newMeter: nextMeter,
                                      );
                                  if (err != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(err.localizedMessage(l10n)),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.speed_rounded, size: 18),
                          label: Text(
                            l10n.updateReadingButton(
                              RawatFormatters.number(
                                item.currentMeter,
                                localeName: l10n.localeName,
                              ),
                              unit,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 2. Kartu Catatan Spesifikasi & Sparepart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            l10n.techSpecsCardTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton.icon(
                            key: const ValueKey<String>(
                              'item_copy_specs_button',
                            ),
                            onPressed: () {
                              final linkedAsset = item.assetId != null
                                  ? ref
                                      .read(assetDetailProvider(item.assetId!))
                                      .value
                                      ?.asset
                                  : null;
                              _copyItemSpecs(context, item, linkedAsset);
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: Text(l10n.copySpecsButton),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.techSpecNote.isEmpty
                            ? l10n.techSpecsEmpty
                            : item.techSpecNote,
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (item.assetId != null &&
                          onOpenAssetDetail != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Consumer(
                          builder: (context, ref, _) {
                            final assetAsync = ref.watch(
                              assetDetailProvider(item.assetId!),
                            );
                            final assetName = assetAsync.value?.asset.name;
                            if (assetName == null) {
                              return const SizedBox.shrink();
                            }
                            return ActionChip(
                              avatar: const Icon(Icons.badge_outlined, size: 16),
                              label: Text(assetName),
                              onPressed: () =>
                                  onOpenAssetDetail!(item.assetId!),
                            );
                          },
                        ),
                      ],
                      if (item.sparePartName != null &&
                          item.sparePartName!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.routineSparePartLabel(item.sparePartName!),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // 3. Riwayat Perawatan
              Text(
                l10n.historyHeading(bundle.logs.length),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (bundle.logs.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(l10n.historyEmpty),
                  ),
                ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (bundle.logs.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  sliver: SliverList.builder(
                    itemCount: bundle.logs.length,
                    itemBuilder: (context, index) {
                      final log = bundle.logs[index];
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: _LogHistoryCard(
                              log: log,
                              unitLabel: unit,
                              onEditNote: () async {
                                final input = await showLogNoteSheet(
                                  context,
                                  itemName: item.name,
                                  initialNote: log.note,
                                  initialCostAmount: log.costAmount,
                                );
                                if (input == null || !context.mounted) {
                                  return;
                                }
                                final saved = await ref
                                    .read(dashboardNotifierProvider.notifier)
                                    .saveLogNote(
                                      logId: log.id,
                                      note: input.note,
                                      costAmount: input.costAmount,
                                      clearCost: input.costAmount == null,
                                    );
                                if (!saved && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l10n.saveNoteFailed)),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _LogHistoryCard extends StatelessWidget {
  const _LogHistoryCard({
    required this.log,
    required this.unitLabel,
    required this.onEditNote,
  });

  final MaintenanceLog log;
  final String unitLabel;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dateStr = RawatFormatters.shortDate(
      log.completedAt,
      localeName: l10n.localeName,
    );
    final subtitle = log.meterReading != null
        ? l10n.historyAtMeter(
            dateStr,
            RawatFormatters.number(
              log.meterReading!,
              localeName: l10n.localeName,
            ),
            unitLabel,
          )
        : dateStr;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.history_rounded),
        title: Text(
          subtitle,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(log.note.isEmpty ? l10n.historyTapToAddNote : log.note),
            if (log.costAmount != null && log.costAmount! > 0) ...[
              const SizedBox(height: 4),
              Text(
                RawatFormatters.currencyIdr(
                  log.costAmount!,
                  localeName: l10n.localeName,
                ),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          tooltip: l10n.editNoteTooltip,
          onPressed: onEditNote,
          icon: const Icon(Icons.edit_note_rounded),
        ),
      ),
    );
  }
}

void _noopEdit(MaintenanceItem _) {}
void _noopDeleted() {}
DateTime _detailPreviewClock() => DateTime(2026, 11, 25);

@Preview(
  name: 'Detail Barang & Riwayat - Light',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Detail Barang & Riwayat - Dark',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Detail Barang Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
Widget itemDetailScreenPreview() {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(),
      ),
      reminderSchedulerProvider.overrideWithValue(
        const InMemoryReminderScheduler(),
      ),
      clockProvider.overrideWithValue(_detailPreviewClock),
    ],
    child: const ItemDetailScreen(
      itemId: 'seed_cuci_ac',
      onEditItem: _noopEdit,
      onDeleted: _noopDeleted,
    ),
  );
}

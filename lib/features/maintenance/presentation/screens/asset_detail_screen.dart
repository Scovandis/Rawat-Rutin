import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/core/widgets/status_badge.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';

class AssetDetailScreen extends ConsumerWidget {
  const AssetDetailScreen({
    required this.assetId,
    required this.onEditAsset,
    required this.onOpenItem,
    required this.onDeleted,
    super.key,
  });

  final String assetId;
  final ValueChanged<AssetIdentity> onEditAsset;
  final ValueChanged<String> onOpenItem;
  final VoidCallback onDeleted;

  Future<void> _copySpecs(
    BuildContext context,
    AssetIdentity asset,
  ) async {
    final l10n = context.l10n;
    final formattedWarranty = asset.warrantyExpiresAt != null
        ? RawatFormatters.shortDate(
            asset.warrantyExpiresAt!,
            localeName: l10n.localeName,
          )
        : null;
    final formatted = asset.formatShareableSpecs(
      categoryLabel: asset.category.localizedLabel(l10n),
      brandLabel: l10n.assetBrandLabel,
      locationLabel: l10n.assetLocationLabel,
      serialLabel: l10n.assetSerialLabel,
      warrantyLabel: l10n.assetWarrantyDateLabel,
      formattedWarrantyDate: formattedWarranty,
    );
    await Clipboard.setData(ClipboardData(text: formatted));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.specsCopiedToast)),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AssetIdentity asset,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.assetDeleteTitle),
        content: Text(l10n.assetDeleteBody(asset.name)),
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
        await ref.read(assetActionsProvider.notifier).deleteAsset(asset.id);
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
    final theme = Theme.of(context);
    final detailAsync = ref.watch(assetDetailProvider(assetId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.assetsScreenTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.assetsScreenTitle)),
        body: EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.itemNotFoundTitle,
          description: localizedErrorMessage(err, l10n),
        ),
      ),
      data: (bundle) {
        final asset = bundle.asset;
        final now = bundle.referenceDate;
        final warrantyDays = asset.warrantyRemainingDays(now);
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          appBar: AppBar(
            title: Text(asset.name),
            actions: [
              IconButton(
                tooltip: l10n.editItemTooltip,
                onPressed: () => onEditAsset(asset),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: l10n.deleteItemTooltip,
                onPressed: () => _confirmDelete(context, ref, asset),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.md),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (asset.photoPath != null &&
                              asset.photoPath!.isNotEmpty) ...[
                            _ResolvedPhotoBanner(photoPath: asset.photoPath!),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      Chip(
                                        label: Text(
                                          asset.category.localizedLabel(l10n),
                                        ),
                                      ),
                                      if (warrantyDays != null)
                                        Chip(
                                          backgroundColor: warrantyDays < 0
                                              ? (isDark
                                                  ? AppColors.criticalRedDarkBg
                                                  : AppColors.criticalRedBg)
                                              : warrantyDays <= 30
                                                  ? (isDark
                                                      ? AppColors.soonAmberDarkBg
                                                      : AppColors.soonAmberBg)
                                                  : (isDark
                                                      ? AppColors.safeGreenDarkBg
                                                      : AppColors.safeGreenBg),
                                          label: Text(
                                            warrantyDays < 0
                                                ? l10n.assetWarrantyExpired
                                                : (warrantyDays <= 30
                                                    ? l10n.assetWarrantyExpiringSoon(
                                                        warrantyDays,
                                                      )
                                                    : l10n.assetWarrantyActive),
                                            style: TextStyle(
                                              color: warrantyDays < 0
                                                  ? (isDark
                                                      ? AppColors
                                                          .criticalRedDarkText
                                                      : AppColors.criticalRedText)
                                                  : warrantyDays <= 30
                                                      ? (isDark
                                                          ? AppColors
                                                              .soonAmberDarkText
                                                          : AppColors
                                                              .soonAmberText)
                                                      : (isDark
                                                          ? AppColors
                                                              .safeGreenDarkText
                                                          : AppColors
                                                              .safeGreenText),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  if (asset.brandModel.isNotEmpty)
                                    _KeyValueLine(
                                      label: l10n.assetBrandLabel,
                                      value: asset.brandModel,
                                    ),
                                  if (asset.storageLocation.isNotEmpty)
                                    _KeyValueLine(
                                      label: l10n.assetLocationLabel,
                                      value: asset.storageLocation,
                                    ),
                                  const SizedBox(height: AppSpacing.sm),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      key: const ValueKey<String>(
                                        'asset_copy_specs_button',
                                      ),
                                      onPressed: () =>
                                          _copySpecs(context, asset),
                                      icon: const Icon(Icons.copy_rounded),
                                      label: Text(l10n.copySpecsButton),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.assetSpecsCardTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (asset.customSpecs.isEmpty)
                                    Text(l10n.techSpecsEmpty)
                                  else
                                    for (final spec in asset.customSpecs)
                                      _KeyValueLine(
                                        label: spec.label,
                                        value: spec.value,
                                      ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.assetWarrantyCardTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (asset.purchaseDate != null)
                                    _KeyValueLine(
                                      label: l10n.assetPurchaseDateLabel,
                                      value: RawatFormatters.shortDate(
                                        asset.purchaseDate!,
                                        localeName: l10n.localeName,
                                      ),
                                    ),
                                  if (asset.purchasePrice != null)
                                    _KeyValueLine(
                                      label: l10n.assetPurchasePriceLabel,
                                      value: RawatFormatters.currencyIdr(
                                        asset.purchasePrice!,
                                        localeName: l10n.localeName,
                                      ),
                                    ),
                                  if (asset.vendorName.isNotEmpty)
                                    _KeyValueLine(
                                      label: l10n.assetVendorLabel,
                                      value: asset.vendorName,
                                    ),
                                  if (asset.serialNumber.isNotEmpty)
                                    _KeyValueLine(
                                      label: l10n.assetSerialLabel,
                                      value: asset.serialNumber,
                                    ),
                                  if (asset.warrantyExpiresAt != null)
                                    _KeyValueLine(
                                      label: l10n.assetWarrantyDateLabel,
                                      value: RawatFormatters.shortDate(
                                        asset.warrantyExpiresAt!,
                                        localeName: l10n.localeName,
                                      ),
                                    ),
                                  if (asset.receiptPhotoPath != null &&
                                      asset.receiptPhotoPath!.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      l10n.assetReceiptPhotoLabel,
                                      style: theme.textTheme.labelMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    _ResolvedPhotoBanner(
                                      photoPath: asset.receiptPhotoPath!,
                                      height: 150,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.assetLinkedTasksTitle(
                              bundle.linkedItems.length,
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          for (final item in bundle.linkedItems) ...[
                            Card(
                              child: ListTile(
                                title: Text(item.name),
                                subtitle: Text(
                                  RawatFormatters.localizedRemainingPrimary(
                                    item,
                                    now,
                                    l10n,
                                  ),
                                ),
                                trailing: StatusBadge(
                                  ratio: item.healthRatio(now),
                                  isOverdue: item.isOverdue(now),
                                ),
                                onTap: () => onOpenItem(item.id),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KeyValueLine extends StatelessWidget {
  const _KeyValueLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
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
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvedPhotoBanner extends ConsumerWidget {
  const _ResolvedPhotoBanner({
    required this.photoPath,
    this.height = 180,
  });

  final String photoPath;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<File?>(
      future: ref.read(mediaServiceProvider).resolvePhotoFile(photoPath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) {
          return const SizedBox.shrink();
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Image.file(
            file,
            height: height,
            width: double.infinity,
            cacheWidth: 900,
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}

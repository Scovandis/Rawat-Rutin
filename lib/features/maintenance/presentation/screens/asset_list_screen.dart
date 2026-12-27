import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';

class AssetListScreen extends ConsumerWidget {
  const AssetListScreen({
    required this.onOpenAsset,
    required this.onAddAsset,
    super.key,
  });

  final ValueChanged<String> onOpenAsset;
  final VoidCallback onAddAsset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final assetsAsync = ref.watch(assetsListProvider);
    final now = ref.read(clockProvider)();

    final hasAssets = assetsAsync.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assetsScreenTitle)),
      floatingActionButton: hasAssets
          ? FloatingActionButton(
              key: const ValueKey<String>('assets_add_fab'),
              onPressed: onAddAsset,
              tooltip: l10n.addAssetButton,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: assetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.loadErrorTitle,
          description: localizedErrorMessage(err, l10n),
          actionLabel: l10n.reloadAction,
          onAction: () => ref.invalidate(assetsListProvider),
        ),
        data: (assets) {
          if (assets.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: EmptyStateView(
                  icon: Icons.badge_outlined,
                  title: l10n.emptyAssetsTitle,
                  description: l10n.emptyAssetsDesc,
                  actionLabel: l10n.addAssetButton,
                  onAction: onAddAsset,
                ),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  96,
                ),
                sliver: SliverList.separated(
                  itemCount: assets.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, index) {
                    final asset = assets[index];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: _AssetListCard(
                          asset: asset,
                          referenceDate: now,
                          onTap: () => onOpenAsset(asset.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AssetListCard extends ConsumerWidget {
  const _AssetListCard({
    required this.asset,
    required this.referenceDate,
    required this.onTap,
  });

  final AssetIdentity asset;
  final DateTime referenceDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final warrantyDays = asset.warrantyRemainingDays(referenceDate);

    return Card(
      child: InkWell(
        key: ValueKey<String>('asset_card_${asset.id}'),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AssetThumbnail(photoPath: asset.photoPath),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Chip(label: Text(asset.category.localizedLabel(l10n))),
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
                                        ? AppColors.criticalRedDarkText
                                        : AppColors.criticalRedText)
                                    : warrantyDays <= 30
                                        ? (isDark
                                            ? AppColors.soonAmberDarkText
                                            : AppColors.soonAmberText)
                                        : (isDark
                                            ? AppColors.safeGreenDarkText
                                            : AppColors.safeGreenText),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (asset.brandModel.isNotEmpty ||
                        asset.storageLocation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        <String>[
                          if (asset.brandModel.isNotEmpty) asset.brandModel,
                          if (asset.storageLocation.isNotEmpty)
                            asset.storageLocation,
                        ].join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssetThumbnail extends ConsumerWidget {
  const _AssetThumbnail({required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (photoPath == null || photoPath!.trim().isEmpty) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(
          Icons.inventory_2_outlined,
          color: theme.colorScheme.primary,
        ),
      );
    }

    return FutureBuilder<File?>(
      future: ref.read(mediaServiceProvider).resolvePhotoFile(photoPath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.broken_image_outlined),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.file(
            file,
            width: 56,
            height: 56,
            cacheWidth: 240,
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}

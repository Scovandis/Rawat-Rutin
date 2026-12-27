import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/core/widgets/empty_state_view.dart';
import 'package:rawat/core/widgets/status_badge.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/shopping/domain/entities/shopping_entry.dart';

class ShoppingNotifier extends AsyncNotifier<List<ShoppingEntry>> {
  @override
  Future<List<ShoppingEntry>> build() async {
    ref.watch(dataRevisionProvider);
    return _loadEntries();
  }

  Future<List<ShoppingEntry>> _loadEntries() async {
    final now = ref.read(clockProvider)();
    final maintRepo = ref.read(maintenanceRepositoryProvider);
    final shopRepo = ref.read(shoppingRepositoryProvider);

    final itemsRes = await maintRepo.getAllItems();
    final checksRes = await shopRepo.getPurchasedItemIds();

    return switch ((itemsRes, checksRes)) {
      (Error<List<MaintenanceItem>>(:final failure), _) =>
        throw FailureException(failure),
      (_, Error<Set<String>>(:final failure)) =>
        throw FailureException(failure),
      (
        Success<List<MaintenanceItem>>(data: final items),
        Success<Set<String>>(data: final purchasedIds),
      ) =>
        items
            .where((item) => item.needsSparePartPurchase(now))
            .map(
              (item) => ShoppingEntry(
                itemId: item.id,
                itemName: item.name,
                sparePartName: item.sparePartName!,
                triggerType: item.triggerType,
                remainingUnits: item.remainingUnits(now),
                unitLabel: item.unitLabel,
                techSpecHint: item.techSpecNote,
                healthRatio: item.healthRatio(now),
                isPurchased: purchasedIds.contains(item.id),
              ),
            )
            .toList()
          ..sort((a, b) => a.healthRatio.compareTo(b.healthRatio)),
    };
  }

  Future<Failure?> togglePurchased(ShoppingEntry entry) async {
    final shopRepo = ref.read(shoppingRepositoryProvider);
    final result = await shopRepo.togglePurchased(
      itemId: entry.itemId,
      isPurchased: !entry.isPurchased,
    );
    if (result case Error<void>(:final failure)) {
      return failure;
    }
    state = AsyncData(await _loadEntries());
    return null;
  }
}

final shoppingNotifierProvider =
    AsyncNotifierProvider<ShoppingNotifier, List<ShoppingEntry>>(
      ShoppingNotifier.new,
    );

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({required this.onOpenItemDetail, super.key});

  final ValueChanged<String> onOpenItemDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncEntries = ref.watch(shoppingNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shoppingTitle),
      ),
      body: asyncEntries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => EmptyStateView(
          icon: Icons.error_outline_rounded,
          title: l10n.shoppingLoadError,
          description: localizedErrorMessage(err, l10n),
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return EmptyStateView(
              icon: Icons.shopping_cart_checkout_rounded,
              title: l10n.shoppingEmptyTitle,
              description: l10n.shoppingEmptyDesc,
            );
          }

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: entries.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.06,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome_outlined, size: 18),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.shoppingBanner,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final entry = entries[index - 1];
                  final urgencyText =
                      RawatFormatters.localizedRemainingFromValues(
                        triggerType: entry.triggerType,
                        remainingUnits: entry.remainingUnits,
                        rawUnitLabel: entry.unitLabel,
                        l10n: l10n,
                      );

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            value: entry.isPurchased,
                            onChanged: (_) async {
                              final failure = await ref
                                  .read(shoppingNotifierProvider.notifier)
                                  .togglePurchased(entry);
                              if (failure != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      failure.localizedMessage(l10n),
                                    ),
                                  ),
                                );
                              }
                            },
                            title: Text(
                              entry.sparePartName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                decoration: entry.isPurchased
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              l10n.shoppingForItem(entry.itemName, urgencyText),
                            ),
                          ),
                          if (entry.techSpecHint.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                              child: Text(
                                l10n.shoppingSpecs(entry.techSpecHint),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.sm,
                              AppSpacing.xs,
                              AppSpacing.sm,
                              AppSpacing.xs,
                            ),
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge(ratio: entry.healthRatio),
                                TextButton.icon(
                                  onPressed: () =>
                                      onOpenItemDetail(entry.itemId),
                                  icon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 16,
                                  ),
                                  label: Text(l10n.viewItemButton),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

void _noopOpenItem(String _) {}
DateTime _shopPreviewClock() => DateTime(2026, 11, 25);

@Preview(
  name: 'Belanja Sparepart Otomatis - Light',
  group: 'Screens',
  size: Size(390, 760),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Belanja Sparepart Otomatis - Dark',
  group: 'Screens',
  size: Size(390, 760),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Belanja Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
Widget shoppingScreenPreview() {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(),
      ),
      shoppingRepositoryProvider.overrideWithValue(
        InMemoryShoppingRepository(),
      ),
      clockProvider.overrideWithValue(_shopPreviewClock),
    ],
    child: const ShoppingScreen(onOpenItemDetail: _noopOpenItem),
  );
}

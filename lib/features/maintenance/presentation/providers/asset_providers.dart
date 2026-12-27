import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

typedef AssetDetailBundle = ({
  AssetIdentity asset,
  List<MaintenanceItem> linkedItems,
  DateTime referenceDate,
});

final assetsListProvider = FutureProvider<List<AssetIdentity>>((ref) async {
  ref.watch(dataRevisionProvider);
  final result = await ref.read(assetRepositoryProvider).getAllAssets();
  return switch (result) {
    Success<List<AssetIdentity>>(:final data) => data,
    Error<List<AssetIdentity>>(:final failure) => throw failure,
  };
});

final assetDetailProvider =
    FutureProvider.family<AssetDetailBundle, String>((ref, assetId) async {
  ref.watch(dataRevisionProvider);
  final assetRes = await ref.read(assetRepositoryProvider).getAssetById(assetId);
  final asset = switch (assetRes) {
    Success<AssetIdentity>(:final data) => data,
    Error<AssetIdentity>(:final failure) => throw failure,
  };
  final itemsRes = await ref.read(maintenanceRepositoryProvider).getAllItems();
  final linkedItems = switch (itemsRes) {
    Success<List<MaintenanceItem>>(:final data) => data
        .where((i) => i.assetId == assetId)
        .toList(growable: false),
    Error<List<MaintenanceItem>>() => const <MaintenanceItem>[],
  };
  return (
    asset: asset,
    linkedItems: linkedItems,
    referenceDate: ref.read(clockProvider)(),
  );
});

class AssetActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<Failure?> saveAsset(AssetIdentity asset) async {
    final result = await ref.read(assetRepositoryProvider).saveAsset(asset);
    if (result case Error<AssetIdentity>(:final failure)) {
      return failure;
    }
    await ref.read(reminderSchedulerProvider).scheduleWarrantyForAsset(asset);
    ref.read(dataRevisionProvider.notifier).bump();
    return null;
  }

  Future<Failure?> deleteAsset(String assetId) async {
    final result = await ref.read(assetRepositoryProvider).deleteAsset(assetId);
    if (result case Error<void>(:final failure)) {
      return failure;
    }
    await ref.read(reminderSchedulerProvider).cancelWarrantyForAsset(assetId);
    ref.read(dataRevisionProvider.notifier).bump();
    return null;
  }
}

final assetActionsProvider = NotifierProvider<AssetActionsNotifier, void>(
  AssetActionsNotifier.new,
);

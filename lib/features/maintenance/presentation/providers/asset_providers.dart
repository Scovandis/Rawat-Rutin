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
    final repo = ref.read(assetRepositoryProvider);
    final existingRes = await repo.getAssetById(asset.id);
    final previous = switch (existingRes) {
      Success<AssetIdentity>(:final data) => data,
      _ => null,
    };

    final result = await repo.saveAsset(asset);
    if (result case Error<AssetIdentity>(:final failure)) {
      return failure;
    }
    await ref.read(reminderSchedulerProvider).scheduleWarrantyForAsset(asset);

    if (previous != null) {
      await _cleanupRemovedPhotos(
        candidates: <String?>[
          if (previous.photoPath != asset.photoPath) previous.photoPath,
          if (previous.receiptPhotoPath != asset.receiptPhotoPath)
            previous.receiptPhotoPath,
        ],
      );
    }
    ref.read(dataRevisionProvider.notifier).bump();
    return null;
  }

  Future<Failure?> deleteAsset(String assetId) async {
    final repo = ref.read(assetRepositoryProvider);
    final existingRes = await repo.getAssetById(assetId);
    final deleted = switch (existingRes) {
      Success<AssetIdentity>(:final data) => data,
      _ => null,
    };

    final result = await repo.deleteAsset(assetId);
    if (result case Error<void>(:final failure)) {
      return failure;
    }
    await ref.read(reminderSchedulerProvider).cancelWarrantyForAsset(assetId);

    if (deleted != null) {
      await _cleanupRemovedPhotos(
        candidates: <String?>[deleted.photoPath, deleted.receiptPhotoPath],
      );
    }
    ref.read(dataRevisionProvider.notifier).bump();
    return null;
  }

  Future<void> _cleanupRemovedPhotos({
    required List<String?> candidates,
  }) async {
    final nonEmpty = candidates
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    if (nonEmpty.isEmpty) {
      return;
    }
    final allRes = await ref.read(assetRepositoryProvider).getAllAssets();
    final referenced = switch (allRes) {
      Success<List<AssetIdentity>>(:final data) => <String>{
          for (final a in data) ...[
            if (a.photoPath != null && a.photoPath!.trim().isNotEmpty)
              a.photoPath!.trim(),
            if (a.receiptPhotoPath != null &&
                a.receiptPhotoPath!.trim().isNotEmpty)
              a.receiptPhotoPath!.trim(),
          ],
        },
      _ => const <String>{},
    };
    final media = ref.read(mediaServiceProvider);
    for (final path in nonEmpty) {
      await media.deletePhotoIfUnused(path, stillReferencedPaths: referenced);
    }
  }
}

final assetActionsProvider = NotifierProvider<AssetActionsNotifier, void>(
  AssetActionsNotifier.new,
);

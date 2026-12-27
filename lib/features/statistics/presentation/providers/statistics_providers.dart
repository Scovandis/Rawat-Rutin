import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/statistics/domain/entities/maintenance_statistics.dart';
import 'package:rawat/features/statistics/domain/usecases/compute_maintenance_statistics.dart';

final computeMaintenanceStatisticsProvider =
    Provider<ComputeMaintenanceStatistics>(
  (ref) => const ComputeMaintenanceStatistics(),
);

final statisticsProvider = FutureProvider<MaintenanceStatistics>((ref) async {
  ref.watch(dataRevisionProvider);
  final maintenanceRepo = ref.read(maintenanceRepositoryProvider);
  final assetRepo = ref.read(assetRepositoryProvider);

  final (itemsRes, logsRes, assetsRes) = await (
    maintenanceRepo.getAllItems(),
    maintenanceRepo.getAllLogs(),
    assetRepo.getAllAssets(),
  ).wait;

  final items = switch (itemsRes) {
    Success<List<MaintenanceItem>>(:final data) => data,
    Error<List<MaintenanceItem>>(:final failure) => throw failure,
  };
  final logs = switch (logsRes) {
    Success<List<MaintenanceLog>>(:final data) => data,
    Error<List<MaintenanceLog>>(:final failure) => throw failure,
  };
  final assets = switch (assetsRes) {
    Success<List<AssetIdentity>>(:final data) => data,
    Error<List<AssetIdentity>>() => const <AssetIdentity>[],
  };

  return ref.read(computeMaintenanceStatisticsProvider)(
    items: items,
    logs: logs,
    assets: assets,
    now: ref.read(clockProvider)(),
  );
});

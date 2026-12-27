import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/statistics/domain/entities/maintenance_statistics.dart';

/// Engine Pure Dart untuk menghitung ringkasan biaya, ranking aset, forecast 30 hari, & kepatuhan.
class ComputeMaintenanceStatistics {
  const ComputeMaintenanceStatistics();

  MaintenanceStatistics call({
    required List<MaintenanceItem> items,
    required List<MaintenanceLog> logs,
    required List<AssetIdentity> assets,
    required DateTime now,
  }) {
    final itemsById = <String, MaintenanceItem>{
      for (final item in items) item.id: item,
    };
    final assetsById = <String, AssetIdentity>{
      for (final asset in assets) asset.id: asset,
    };

    var monthlyCost = 0;
    var yearlyCost = 0;
    var completedThisYear = 0;
    var complianceOnTime = 0;
    var complianceDelayed = 0;

    final groupCosts = <String, _ExpenseGroupAccumulator>{};
    final itemCostTotals = <String, List<int>>{};

    for (final log in logs) {
      if (log.isOnTime) {
        complianceOnTime++;
      } else {
        complianceDelayed++;
      }

      final cost = log.costAmount;
      if (cost != null && cost >= 0) {
        itemCostTotals.putIfAbsent(log.itemId, () => <int>[]).add(cost);
      }

      if (log.completedAt.year == now.year) {
        completedThisYear++;
        if (cost != null && cost > 0) {
          yearlyCost += cost;
          if (log.completedAt.month == now.month) {
            monthlyCost += cost;
          }

          final item = itemsById[log.itemId];
          final assetId = item?.assetId;
          final asset = assetId != null ? assetsById[assetId] : null;
          final groupKey = asset != null
              ? 'asset:${asset.id}'
              : 'item:${log.itemId}';
          final groupLabel = asset?.name ?? item?.name ?? log.itemId;

          final existing = groupCosts[groupKey];
          if (existing == null) {
            groupCosts[groupKey] = _ExpenseGroupAccumulator(
              id: asset?.id ?? log.itemId,
              label: groupLabel,
              isAsset: asset != null,
              totalCost: cost,
              serviceCount: 1,
            );
          } else {
            existing.totalCost += cost;
            existing.serviceCount += 1;
          }
        }
      }
    }

    var pendingCount = 0;
    var forecast30DaysCost = 0;
    var forecastUpcomingTaskCount = 0;

    for (final item in items) {
      final level = item.healthLevel(now);
      if (item.isOverdue(now) || level != HealthLevel.safe) {
        pendingCount++;
      }

      final isUpcomingIn30Days = switch (item.triggerType) {
        TriggerType.time => item.remainingUnits(now) <= 30,
        TriggerType.usage => item.isOverdue(now) || level == HealthLevel.soon,
      };
      if (isUpcomingIn30Days) {
        forecastUpcomingTaskCount++;
        final historyCosts = itemCostTotals[item.id];
        if (historyCosts != null && historyCosts.isNotEmpty) {
          final sum = historyCosts.fold<int>(0, (acc, v) => acc + v);
          forecast30DaysCost += (sum / historyCosts.length).round();
        }
      }
    }

    final sortedGroups = groupCosts.values.toList(growable: false)
      ..sort((a, b) => b.totalCost.compareTo(a.totalCost));
    final expenseRanking = sortedGroups.map((g) {
      final fraction = yearlyCost > 0 ? g.totalCost / yearlyCost : 0.0;
      return AssetExpenseRank(
        id: g.id,
        label: g.label,
        totalCost: g.totalCost,
        shareFraction: fraction,
        sharePercent: (fraction * 100).round(),
        serviceCount: g.serviceCount,
        isAsset: g.isAsset,
      );
    }).toList(growable: false);

    final totalCompliance = complianceOnTime + complianceDelayed;
    final complianceRate =
        totalCompliance == 0 ? null : complianceOnTime / totalCompliance;

    return MaintenanceStatistics(
      monthlyCost: monthlyCost,
      yearlyCost: yearlyCost,
      completedCount: completedThisYear,
      pendingCount: pendingCount,
      expenseRanking: expenseRanking,
      forecast30DaysCost: forecast30DaysCost,
      forecastUpcomingTaskCount: forecastUpcomingTaskCount,
      complianceOnTimeCount: complianceOnTime,
      complianceDelayedCount: complianceDelayed,
      complianceRate: complianceRate,
    );
  }
}

class _ExpenseGroupAccumulator {
  _ExpenseGroupAccumulator({
    required this.id,
    required this.label,
    required this.isAsset,
    required this.totalCost,
    required this.serviceCount,
  });

  final String id;
  final String label;
  final bool isAsset;
  int totalCost;
  int serviceCount;
}

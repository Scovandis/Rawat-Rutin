import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/statistics/domain/usecases/compute_maintenance_statistics.dart';

void main() {
  const computeStats = ComputeMaintenanceStatistics();

  group('ComputeMaintenanceStatistics', () {
    test('data kosong mengembalikan angka nol dan complianceRate null', () {
      final stats = computeStats(
        items: const <MaintenanceItem>[],
        logs: const <MaintenanceLog>[],
        assets: const <AssetIdentity>[],
        now: DateTime(2026, 11, 25),
      );

      expect(stats.monthlyCost, 0);
      expect(stats.yearlyCost, 0);
      expect(stats.completedCount, 0);
      expect(stats.pendingCount, 0);
      expect(stats.expenseRanking, isEmpty);
      expect(stats.forecast30DaysCost, 0);
      expect(stats.forecastUpcomingTaskCount, 0);
      expect(stats.complianceRate, isNull);
    });

    test(
      'mengagregasi biaya bulanan/tahunan, grouping aset vs item, forecast 30 hari, & kepatuhan',
      () {
        final now = DateTime(2026, 11, 25);
        const carAsset = AssetIdentity(
          id: 'asset_mobil',
          name: 'Mobil Harian',
          category: MaintenanceCategory.vehicle,
        );

        final items = <MaintenanceItem>[
          MaintenanceItem(
            id: 'item_oli',
            name: 'Ganti Oli Mesin',
            category: MaintenanceCategory.vehicle,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 9, 6),
            assetId: carAsset.id,
          ),
          MaintenanceItem(
            id: 'item_ban',
            name: 'Cek Ban & Spooring',
            category: MaintenanceCategory.vehicle,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 30,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 10, 15),
            assetId: carAsset.id,
          ),
          MaintenanceItem(
            id: 'item_ac',
            name: 'Cuci AC',
            category: MaintenanceCategory.homeElectronics,
            scope: MaintenanceScope.household,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 10, 26),
          ),
        ];

        final logs = <MaintenanceLog>[
          MaintenanceLog(
            id: 'l1',
            itemId: 'item_oli',
            completedAt: DateTime(2026, 11, 10),
            previousLastCompletedAt: DateTime(2026, 8, 10),
            costAmount: 400000,
            dueAtCompletion: DateTime(2026, 11, 10),
            wasSnoozed: false,
          ),
          MaintenanceLog(
            id: 'l2',
            itemId: 'item_oli',
            completedAt: DateTime(2026, 8, 10),
            previousLastCompletedAt: DateTime(2026, 5, 10),
            costAmount: 600000,
            dueAtCompletion: DateTime(2026, 8, 12),
            wasSnoozed: true,
          ),
          MaintenanceLog(
            id: 'l3',
            itemId: 'item_ban',
            completedAt: DateTime(2026, 11, 20),
            previousLastCompletedAt: DateTime(2026, 10, 18),
            costAmount: 250000,
            dueAtCompletion: DateTime(2026, 11, 18),
            wasSnoozed: false,
          ),
          MaintenanceLog(
            id: 'l4',
            itemId: 'item_ac',
            completedAt: DateTime(2026, 11, 2),
            previousLastCompletedAt: DateTime(2026, 8, 2),
            costAmount: 250000,
            dueAtCompletion: DateTime(2026, 11, 5),
          ),
          MaintenanceLog(
            id: 'l5',
            itemId: 'item_ac',
            completedAt: DateTime(2025, 12, 1),
            previousLastCompletedAt: DateTime(2025, 9, 1),
            costAmount: 300000,
            dueAtCompletion: DateTime(2025, 12, 1),
          ),
        ];

        final stats = computeStats(
          items: items,
          logs: logs,
          assets: <AssetIdentity>[carAsset],
          now: now,
        );

        expect(stats.monthlyCost, 900000);
        expect(stats.yearlyCost, 1500000);
        expect(stats.completedCount, 4);
        expect(stats.pendingCount, 2);

        expect(stats.expenseRanking.length, 2);
        expect(stats.expenseRanking[0].label, 'Mobil Harian');
        expect(stats.expenseRanking[0].totalCost, 1250000);
        expect(stats.expenseRanking[0].isAsset, isTrue);
        expect(stats.expenseRanking[0].sharePercent, 83);
        expect(stats.expenseRanking[1].label, 'Cuci AC');
        expect(stats.expenseRanking[1].totalCost, 250000);
        expect(stats.expenseRanking[1].sharePercent, 17);

        expect(stats.forecastUpcomingTaskCount, 2);
        expect(stats.forecast30DaysCost, 750000);

        expect(stats.complianceOnTimeCount, 3);
        expect(stats.complianceDelayedCount, 2);
        expect(stats.compliancePercent, 60);
      },
    );
  });
}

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
          // Jatuh tempo dalam 10 hari ke depan (termasuk forecast 30 hari)
          MaintenanceItem(
            id: 'item_oli',
            name: 'Ganti Oli Mesin',
            category: MaintenanceCategory.vehicle,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 9, 6), // due 5 Des -> sisa 10 hari
            assetId: carAsset.id,
          ),
          // Jatuh tempo bulan lalu -> terlambat (pending + forecast 30 hari)
          MaintenanceItem(
            id: 'item_ban',
            name: 'Cek Ban & Spooring',
            category: MaintenanceCategory.vehicle,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 30,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 10, 15), // due 14 Nov -> overdue
            assetId: carAsset.id,
          ),
          // Masih 60 hari lagi -> tidak masuk pending & tidak masuk forecast 30 hari
          MaintenanceItem(
            id: 'item_ac',
            name: 'Cuci AC',
            category: MaintenanceCategory.homeElectronics,
            scope: MaintenanceScope.household,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 10, 26), // due 24 Jan -> sisa 60h
          ),
        ];

        final logs = <MaintenanceLog>[
          // Bulan ini (Nov 2026), tepat waktu, Mobil Harian (400rb)
          MaintenanceLog(
            id: 'l1',
            itemId: 'item_oli',
            completedAt: DateTime(2026, 11, 10),
            previousLastCompletedAt: DateTime(2026, 8, 10),
            costAmount: 400000,
            dueAtCompletion: DateTime(2026, 11, 10),
            wasSnoozed: false,
          ),
          // Agustus 2026, snoozed (tidak on-time), Mobil Harian item_oli (600rb -> avg item_oli = 500rb)
          MaintenanceLog(
            id: 'l2',
            itemId: 'item_oli',
            completedAt: DateTime(2026, 8, 10),
            previousLastCompletedAt: DateTime(2026, 5, 10),
            costAmount: 600000,
            dueAtCompletion: DateTime(2026, 8, 12),
            wasSnoozed: true,
          ),
          // Bulan ini, item_ban 250rb, terlambat 2 hari
          MaintenanceLog(
            id: 'l3',
            itemId: 'item_ban',
            completedAt: DateTime(2026, 11, 20),
            previousLastCompletedAt: DateTime(2026, 10, 18),
            costAmount: 250000,
            dueAtCompletion: DateTime(2026, 11, 18),
            wasSnoozed: false,
          ),
          // Bulan ini, Cuci AC tanpa aset 250rb, tepat waktu
          MaintenanceLog(
            id: 'l4',
            itemId: 'item_ac',
            completedAt: DateTime(2026, 11, 2),
            previousLastCompletedAt: DateTime(2026, 8, 2),
            costAmount: 250000,
            dueAtCompletion: DateTime(2026, 11, 5),
          ),
          // Tahun lalu (2025): dihitung pada kepatuhan & histori, tidak masuk total 2026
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

        // Bulan Nov 2026: 400rb + 250rb + 250rb = 900.000
        expect(stats.monthlyCost, 900000);
        // Tahun 2026: 900rb + 600rb = 1.500.000
        expect(stats.yearlyCost, 1500000);
        expect(stats.completedCount, 4);
        // item_oli (sisa 10d = soon, karena interval 90d threshold 25% = 22.5d) + item_ban (overdue) -> 2
        expect(stats.pendingCount, 2);

        // Ranking: Mobil Harian (1.250.000 = 83%) di atas Cuci AC (250.000 = 17%)
        expect(stats.expenseRanking.length, 2);
        expect(stats.expenseRanking[0].label, 'Mobil Harian');
        expect(stats.expenseRanking[0].totalCost, 1250000);
        expect(stats.expenseRanking[0].isAsset, isTrue);
        expect(stats.expenseRanking[0].sharePercent, 83);
        expect(stats.expenseRanking[1].label, 'Cuci AC');
        expect(stats.expenseRanking[1].totalCost, 250000);
        expect(stats.expenseRanking[1].sharePercent, 17);

        // Forecast 30d: avg(item_oli)=500rb + avg(item_ban)=250rb = 750.000
        expect(stats.forecastUpcomingTaskCount, 2);
        expect(stats.forecast30DaysCost, 750000);

        // Kepatuhan total 5 log: l1 (ok), l2 (snooze), l3 (late), l4 (ok), l5 (ok) -> 3/5 = 60%
        expect(stats.complianceOnTimeCount, 3);
        expect(stats.complianceDelayedCount, 2);
        expect(stats.compliancePercent, 60);
      },
    );
  });
}

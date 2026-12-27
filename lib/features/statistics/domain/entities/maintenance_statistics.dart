import 'package:equatable/equatable.dart';

/// Entri ranking pengeluaran tahunan untuk 1 aset (atau 1 barang bila belum ditautkan ke aset).
class AssetExpenseRank extends Equatable {
  const AssetExpenseRank({
    required this.id,
    required this.label,
    required this.totalCost,
    required this.shareFraction,
    required this.sharePercent,
    required this.serviceCount,
    this.isAsset = false,
  });

  final String id;
  final String label;
  final int totalCost;
  final double shareFraction;
  final int sharePercent;
  final int serviceCount;
  final bool isAsset;

  @override
  List<Object?> get props => <Object?>[
        id,
        label,
        totalCost,
        shareFraction,
        sharePercent,
        serviceCount,
        isAsset,
      ];
}

/// Ringkasan statistik, kepatuhan jadwal, ranking biaya aset, dan forecast 30 hari.
class MaintenanceStatistics extends Equatable {
  const MaintenanceStatistics({
    required this.monthlyCost,
    required this.yearlyCost,
    required this.completedCount,
    required this.pendingCount,
    required this.expenseRanking,
    required this.forecast30DaysCost,
    required this.forecastUpcomingTaskCount,
    required this.complianceOnTimeCount,
    required this.complianceDelayedCount,
    required this.complianceRate,
  });

  final int monthlyCost;
  final int yearlyCost;

  /// Jumlah tugas/servis selesai tercatat pada tahun berjalan.
  final int completedCount;

  /// Jumlah tugas yang sedang terlambat atau mendekati jadwal (segera).
  final int pendingCount;

  /// Diurutkan menurun dari biaya terbesar pada tahun berjalan.
  final List<AssetExpenseRank> expenseRanking;

  /// Estimasi pengeluaran 30 hari ke depan berbasis rata-rata biaya riwayat tiap tugas yang jatuh tempo.
  final int forecast30DaysCost;
  final int forecastUpcomingTaskCount;

  /// Dihitung dari seluruh riwayat menggunakan `MaintenanceLog.isOnTime`.
  final int complianceOnTimeCount;
  final int complianceDelayedCount;

  /// Bernilai null jika belum ada riwayat servis sama sekali.
  final double? complianceRate;

  int get complianceTotalCount =>
      complianceOnTimeCount + complianceDelayedCount;

  int? get compliancePercent =>
      complianceRate == null ? null : (complianceRate! * 100).round();

  @override
  List<Object?> get props => <Object?>[
        monthlyCost,
        yearlyCost,
        completedCount,
        pendingCount,
        expenseRanking,
        forecast30DaysCost,
        forecastUpcomingTaskCount,
        complianceOnTimeCount,
        complianceDelayedCount,
        complianceRate,
      ];
}

import 'package:equatable/equatable.dart';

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
  final int completedCount;
  final int pendingCount;
  final List<AssetExpenseRank> expenseRanking;
  final int forecast30DaysCost;
  final int forecastUpcomingTaskCount;
  final int complianceOnTimeCount;
  final int complianceDelayedCount;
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

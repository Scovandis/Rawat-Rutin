import 'package:equatable/equatable.dart';

class MaintenanceLog extends Equatable {
  const MaintenanceLog({
    required this.id,
    required this.itemId,
    required this.completedAt,
    required this.previousLastCompletedAt,
    this.meterReading,
    this.note = '',
    this.previousLastCompletedMeter = 0,
    this.costAmount,
    this.dueAtCompletion,
    this.wasSnoozed = false,
  });

  final String id;
  final String itemId;
  final DateTime completedAt;
  final int? meterReading;

  /// Catatan teknis servis (merek oli, nama teknisi AC + WA, dosis vitamin, dsb.).
  final String note;

  /// Menyimpan titik siklus sebelumnya agar fitur 1-Tap Undo mengembalikan state secara akurat.
  final DateTime previousLastCompletedAt;
  final int previousLastCompletedMeter;

  /// Biaya servis aktual (Rupiah) untuk ringkasan pengeluaran & forecast.
  final int? costAmount;

  /// Snapshot tanggal jatuh tempo saat servis diselesaikan (untuk rasio kepatuhan).
  final DateTime? dueAtCompletion;

  /// Menandai apakah item sempat ditunda (snooze) pada siklus yang diselesaikan.
  final bool wasSnoozed;

  /// Bernilai true bila selesai tidak melewati jatuh tempo dan tidak ditunda snooze.
  bool get isOnTime {
    if (wasSnoozed) {
      return false;
    }
    final due = dueAtCompletion;
    if (due == null) {
      return true;
    }
    final completedDay = DateTime(
      completedAt.year,
      completedAt.month,
      completedAt.day,
    );
    final dueDay = DateTime(due.year, due.month, due.day);
    return !completedDay.isAfter(dueDay);
  }

  MaintenanceLog copyWith({
    String? id,
    String? itemId,
    DateTime? completedAt,
    int? meterReading,
    String? note,
    DateTime? previousLastCompletedAt,
    int? previousLastCompletedMeter,
    int? costAmount,
    bool clearCostAmount = false,
    DateTime? dueAtCompletion,
    bool? wasSnoozed,
  }) {
    return MaintenanceLog(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      completedAt: completedAt ?? this.completedAt,
      meterReading: meterReading ?? this.meterReading,
      note: note ?? this.note,
      previousLastCompletedAt:
          previousLastCompletedAt ?? this.previousLastCompletedAt,
      previousLastCompletedMeter:
          previousLastCompletedMeter ?? this.previousLastCompletedMeter,
      costAmount: clearCostAmount ? null : (costAmount ?? this.costAmount),
      dueAtCompletion: dueAtCompletion ?? this.dueAtCompletion,
      wasSnoozed: wasSnoozed ?? this.wasSnoozed,
    );
  }

  @override
  List<Object?> get props => [
        id,
        itemId,
        completedAt,
        meterReading,
        note,
        previousLastCompletedAt,
        previousLastCompletedMeter,
        costAmount,
        dueAtCompletion,
        wasSnoozed,
      ];
}

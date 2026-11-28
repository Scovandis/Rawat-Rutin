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

  MaintenanceLog copyWith({
    String? id,
    String? itemId,
    DateTime? completedAt,
    int? meterReading,
    String? note,
    DateTime? previousLastCompletedAt,
    int? previousLastCompletedMeter,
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
      ];
}

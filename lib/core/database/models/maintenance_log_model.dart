import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';

class MaintenanceLogModel {
  const MaintenanceLogModel({
    required this.id,
    required this.itemId,
    required this.completedAtMs,
    required this.previousLastCompletedAtMs,
    this.meterReading,
    this.note = '',
    this.previousLastCompletedMeter = 0,
    this.costAmount,
    this.dueAtCompletionMs,
    this.wasSnoozed = 0,
  });

  factory MaintenanceLogModel.fromEntity(MaintenanceLog entity) {
    return MaintenanceLogModel(
      id: entity.id,
      itemId: entity.itemId,
      completedAtMs: entity.completedAt.millisecondsSinceEpoch,
      meterReading: entity.meterReading,
      note: entity.note,
      previousLastCompletedAtMs:
          entity.previousLastCompletedAt.millisecondsSinceEpoch,
      previousLastCompletedMeter: entity.previousLastCompletedMeter,
      costAmount: entity.costAmount,
      dueAtCompletionMs: entity.dueAtCompletion?.millisecondsSinceEpoch,
      wasSnoozed: entity.wasSnoozed ? 1 : 0,
    );
  }

  factory MaintenanceLogModel.fromMap(Map<String, Object?> map) {
    return MaintenanceLogModel(
      id: map['id']! as String,
      itemId: map['item_id']! as String,
      completedAtMs: (map['completed_at_ms']! as num).toInt(),
      meterReading: (map['meter_reading'] as num?)?.toInt(),
      note: (map['note'] as String?) ?? '',
      previousLastCompletedAtMs:
          (map['previous_last_completed_at_ms']! as num).toInt(),
      previousLastCompletedMeter:
          (map['previous_last_completed_meter'] as num?)?.toInt() ?? 0,
      costAmount: (map['cost_amount'] as num?)?.toInt(),
      dueAtCompletionMs: (map['due_at_completion_ms'] as num?)?.toInt(),
      wasSnoozed: (map['was_snoozed'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String itemId;
  final int completedAtMs;
  final int? meterReading;
  final String note;
  final int previousLastCompletedAtMs;
  final int previousLastCompletedMeter;
  final int? costAmount;
  final int? dueAtCompletionMs;
  final int wasSnoozed;

  MaintenanceLog toEntity() {
    return MaintenanceLog(
      id: id,
      itemId: itemId,
      completedAt: DateTime.fromMillisecondsSinceEpoch(completedAtMs),
      meterReading: meterReading,
      note: note,
      previousLastCompletedAt:
          DateTime.fromMillisecondsSinceEpoch(previousLastCompletedAtMs),
      previousLastCompletedMeter: previousLastCompletedMeter,
      costAmount: costAmount,
      dueAtCompletion: dueAtCompletionMs != null
          ? DateTime.fromMillisecondsSinceEpoch(dueAtCompletionMs!)
          : null,
      wasSnoozed: wasSnoozed == 1,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'item_id': itemId,
      'completed_at_ms': completedAtMs,
      'meter_reading': meterReading,
      'note': note,
      'previous_last_completed_at_ms': previousLastCompletedAtMs,
      'previous_last_completed_meter': previousLastCompletedMeter,
      'cost_amount': costAmount,
      'due_at_completion_ms': dueAtCompletionMs,
      'was_snoozed': wasSnoozed,
    };
  }
}

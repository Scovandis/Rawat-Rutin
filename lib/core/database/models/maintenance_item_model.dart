import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

class MaintenanceItemModel {
  const MaintenanceItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.scope,
    required this.triggerType,
    required this.intervalValue,
    required this.unitLabel,
    required this.lastCompletedAtMs,
    this.assigneeName,
    this.lastCompletedMeter = 0,
    this.currentMeter = 0,
    this.techSpecNote = '',
    this.sparePartName,
    this.snoozedUntilMs,
    this.assetId,
  });

  factory MaintenanceItemModel.fromEntity(MaintenanceItem entity) {
    return MaintenanceItemModel(
      id: entity.id,
      name: entity.name,
      category: entity.category.name,
      scope: entity.scope.name,
      assigneeName: entity.assigneeName,
      triggerType: entity.triggerType.name,
      intervalValue: entity.intervalValue,
      unitLabel: entity.unitLabel,
      lastCompletedAtMs: entity.lastCompletedAt.millisecondsSinceEpoch,
      lastCompletedMeter: entity.lastCompletedMeter,
      currentMeter: entity.currentMeter,
      techSpecNote: entity.techSpecNote,
      sparePartName: entity.sparePartName,
      snoozedUntilMs: entity.snoozedUntil?.millisecondsSinceEpoch,
      assetId: entity.assetId,
    );
  }

  factory MaintenanceItemModel.fromMap(Map<String, Object?> map) {
    return MaintenanceItemModel(
      id: map['id']! as String,
      name: map['name']! as String,
      category: map['category']! as String,
      scope: map['scope']! as String,
      assigneeName: map['assignee_name'] as String?,
      triggerType: map['trigger_type']! as String,
      intervalValue: (map['interval_value']! as num).toInt(),
      unitLabel: map['unit_label']! as String,
      lastCompletedAtMs: (map['last_completed_at_ms']! as num).toInt(),
      lastCompletedMeter: (map['last_completed_meter'] as num?)?.toInt() ?? 0,
      currentMeter: (map['current_meter'] as num?)?.toInt() ?? 0,
      techSpecNote: (map['tech_spec_note'] as String?) ?? '',
      sparePartName: map['spare_part_name'] as String?,
      snoozedUntilMs: (map['snoozed_until_ms'] as num?)?.toInt(),
      assetId: map['asset_id'] as String?,
    );
  }

  final String id;
  final String name;
  final String category;
  final String scope;
  final String? assigneeName;
  final String triggerType;
  final int intervalValue;
  final String unitLabel;
  final int lastCompletedAtMs;
  final int lastCompletedMeter;
  final int currentMeter;
  final String techSpecNote;
  final String? sparePartName;
  final int? snoozedUntilMs;
  final String? assetId;

  MaintenanceItem toEntity() {
    final parsedCategory = MaintenanceCategory.values.firstWhere(
      (c) => c.name == category,
      orElse: () => MaintenanceCategory.homeElectronics,
    );
    final parsedScope = MaintenanceScope.values.firstWhere(
      (s) => s.name == scope,
      orElse: () => MaintenanceScope.personal,
    );
    final parsedTrigger = TriggerType.values.firstWhere(
      (t) => t.name == triggerType,
      orElse: () => TriggerType.time,
    );

    return MaintenanceItem(
      id: id,
      name: name,
      category: parsedCategory,
      scope: parsedScope,
      assigneeName: assigneeName,
      triggerType: parsedTrigger,
      intervalValue: intervalValue,
      unitLabel: unitLabel,
      lastCompletedAt:
          DateTime.fromMillisecondsSinceEpoch(lastCompletedAtMs),
      lastCompletedMeter: lastCompletedMeter,
      currentMeter: currentMeter,
      techSpecNote: techSpecNote,
      sparePartName: sparePartName,
      snoozedUntil: snoozedUntilMs != null
          ? DateTime.fromMillisecondsSinceEpoch(snoozedUntilMs!)
          : null,
      assetId: assetId,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'category': category,
      'scope': scope,
      'assignee_name': assigneeName,
      'trigger_type': triggerType,
      'interval_value': intervalValue,
      'unit_label': unitLabel,
      'last_completed_at_ms': lastCompletedAtMs,
      'last_completed_meter': lastCompletedMeter,
      'current_meter': currentMeter,
      'tech_spec_note': techSpecNote,
      'spare_part_name': sparePartName,
      'snoozed_until_ms': snoozedUntilMs,
      'asset_id': assetId,
    };
  }
}

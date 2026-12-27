import 'package:equatable/equatable.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class TemplateTaskPreset extends Equatable {
  const TemplateTaskPreset({
    required this.id,
    required this.nameId,
    required this.nameEn,
    required this.triggerType,
    required this.intervalValue,
    required this.unitLabel,
    required this.techSpecId,
    required this.techSpecEn,
    this.sparePartId,
    this.sparePartEn,
  });

  final String id;
  final String nameId;
  final String nameEn;
  final TriggerType triggerType;
  final int intervalValue;
  final String unitLabel;
  final String techSpecId;
  final String techSpecEn;
  final String? sparePartId;
  final String? sparePartEn;

  String localizedName(String localeName) =>
      localeName.startsWith('en') ? nameEn : nameId;

  String localizedTechSpec(String localeName) =>
      localeName.startsWith('en') ? techSpecEn : techSpecId;

  String? localizedSparePart(String localeName) =>
      localeName.startsWith('en') ? sparePartEn : sparePartId;

  @override
  List<Object?> get props => [
        id,
        nameId,
        nameEn,
        triggerType,
        intervalValue,
        unitLabel,
        techSpecId,
        techSpecEn,
        sparePartId,
        sparePartEn,
      ];
}

class TemplatePack extends Equatable {
  const TemplatePack({
    required this.id,
    required this.category,
    required this.titleId,
    required this.titleEn,
    required this.subtitleId,
    required this.subtitleEn,
    required this.tasks,
  });

  final String id;
  final MaintenanceCategory category;
  final String titleId;
  final String titleEn;
  final String subtitleId;
  final String subtitleEn;
  final List<TemplateTaskPreset> tasks;

  String localizedTitle(String localeName) =>
      localeName.startsWith('en') ? titleEn : titleId;

  String localizedSubtitle(String localeName) =>
      localeName.startsWith('en') ? subtitleEn : subtitleId;

  @override
  List<Object?> get props => [
        id,
        category,
        titleId,
        titleEn,
        subtitleId,
        subtitleEn,
        tasks,
      ];
}

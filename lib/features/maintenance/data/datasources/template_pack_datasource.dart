import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/template_pack.dart';
import 'package:rawat/features/maintenance/domain/repositories/template_pack_repository.dart';

class AssetTemplatePackRepository implements TemplatePackRepository {
  const AssetTemplatePackRepository([
    this._assetPath = 'assets/templates/maintenance_packs.json',
  ]);

  final String _assetPath;

  static List<TemplatePack> parseJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('Root JSON template bukan objek');
    }
    final rawPacks = decoded['packs'];
    if (rawPacks is! List<Object?>) {
      throw const FormatException('Field packs tidak valid');
    }
    final result = <TemplatePack>[];
    for (final rawPack in rawPacks) {
      if (rawPack is! Map<Object?, Object?>) {
        continue;
      }
      final categoryName = rawPack['category']?.toString() ?? '';
      final category = MaintenanceCategory.values.firstWhere(
        (c) => c.name == categoryName,
        orElse: () => MaintenanceCategory.homeElectronics,
      );
      final rawTasks = rawPack['tasks'];
      final tasks = <TemplateTaskPreset>[];
      if (rawTasks is List<Object?>) {
        for (final rawTask in rawTasks) {
          if (rawTask is! Map<Object?, Object?>) {
            continue;
          }
          final triggerName = rawTask['trigger_type']?.toString() ?? 'time';
          final trigger = TriggerType.values.firstWhere(
            (t) => t.name == triggerName,
            orElse: () => TriggerType.time,
          );
          final interval = (rawTask['interval_value'] as num?)?.toInt() ?? 30;
          if (interval <= 0) {
            continue;
          }
          tasks.add(
            TemplateTaskPreset(
              id: rawTask['id']?.toString() ?? '',
              nameId: rawTask['name_id']?.toString() ?? '',
              nameEn: rawTask['name_en']?.toString() ?? '',
              triggerType: trigger,
              intervalValue: interval,
              unitLabel: rawTask['unit_label']?.toString() ?? 'hari',
              techSpecId: rawTask['tech_spec_id']?.toString() ?? '',
              techSpecEn: rawTask['tech_spec_en']?.toString() ?? '',
              sparePartId: rawTask['spare_part_id']?.toString(),
              sparePartEn: rawTask['spare_part_en']?.toString(),
            ),
          );
        }
      }
      if (tasks.isEmpty) {
        continue;
      }
      result.add(
        TemplatePack(
          id: rawPack['id']?.toString() ?? '',
          category: category,
          titleId: rawPack['title_id']?.toString() ?? '',
          titleEn: rawPack['title_en']?.toString() ?? '',
          subtitleId: rawPack['subtitle_id']?.toString() ?? '',
          subtitleEn: rawPack['subtitle_en']?.toString() ?? '',
          tasks: List<TemplateTaskPreset>.unmodifiable(tasks),
        ),
      );
    }
    return List<TemplatePack>.unmodifiable(result);
  }

  @override
  Future<Result<List<TemplatePack>>> loadPacks() async {
    try {
      final raw = await rootBundle.loadString(_assetPath);
      return Success(parseJsonString(raw));
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat paket template perawatan.',
          cause: e,
          code: FailureCode.databaseLoadItems,
        ),
      );
    }
  }
}

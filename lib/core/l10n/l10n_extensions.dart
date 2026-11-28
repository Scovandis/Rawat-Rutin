import 'package:cupertino_ui/cupertino_ui.dart' as cui;
import 'package:flutter_localizations/flutter_localizations.dart' as fl_l10n;
import 'package:material_ui/material_ui.dart';
import 'package:rawat/features/maintenance/domain/entities/item_template.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/l10n/app_localizations.dart';

/// Delegates lengkap yang kompatibel dengan package:material_ui & package:cupertino_ui.
final List<LocalizationsDelegate<dynamic>> rawatLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  cui.GlobalCupertinoLocalizations.delegate,
  fl_l10n.GlobalWidgetsLocalizations.delegate,
];

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension MaintenanceCategoryL10n on MaintenanceCategory {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MaintenanceCategory.vehicle => l10n.catVehicle,
        MaintenanceCategory.homeElectronics => l10n.catHomeElectronics,
        MaintenanceCategory.hobby => l10n.catHobby,
        MaintenanceCategory.personalHealth => l10n.catPersonalHealth,
      };
}

extension MaintenanceScopeL10n on MaintenanceScope {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MaintenanceScope.personal => l10n.scopePersonal,
        MaintenanceScope.household => l10n.scopeHousehold,
      };
}

extension TriggerTypeL10n on TriggerType {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        TriggerType.time => l10n.triggerTime,
        TriggerType.usage => l10n.triggerUsage,
      };
}

extension ItemTemplateL10n on ItemTemplate {
  String localizedName(AppLocalizations l10n) => switch (id) {
        'tpl_ac' => l10n.tplAcName,
        'tpl_motor_oil' => l10n.tplMotorOilName,
        'tpl_water_filter' => l10n.tplWaterFilterName,
        'tpl_fridge' => l10n.tplFridgeName,
        'tpl_aquarium' => l10n.tplAquariumName,
        'tpl_plant' => l10n.tplPlantName,
        'tpl_toothbrush' => l10n.tplToothbrushName,
        'tpl_vitamin' => l10n.tplVitaminName,
        _ => name,
      };

  String localizedTechSpec(AppLocalizations l10n) => switch (id) {
        'tpl_ac' => l10n.tplAcSpec,
        'tpl_motor_oil' => l10n.tplMotorOilSpec,
        'tpl_water_filter' => l10n.tplWaterFilterSpec,
        'tpl_fridge' => l10n.tplFridgeSpec,
        'tpl_aquarium' => l10n.tplAquariumSpec,
        'tpl_plant' => l10n.tplPlantSpec,
        'tpl_toothbrush' => l10n.tplToothbrushSpec,
        'tpl_vitamin' => l10n.tplVitaminSpec,
        _ => defaultTechSpec,
      };

  String? localizedSparePart(AppLocalizations l10n) => switch (id) {
        'tpl_motor_oil' => l10n.tplMotorOilPart,
        'tpl_water_filter' => l10n.tplWaterFilterPart,
        'tpl_aquarium' => l10n.tplAquariumPart,
        'tpl_plant' => l10n.tplPlantPart,
        'tpl_toothbrush' => l10n.tplToothbrushPart,
        'tpl_vitamin' => l10n.tplVitaminPart,
        _ => defaultSparePart,
      };

  String localizedUnit(AppLocalizations l10n) =>
      triggerType == TriggerType.time ? l10n.unitDays : unitLabel;
}

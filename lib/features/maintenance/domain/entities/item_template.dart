import 'package:equatable/equatable.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class ItemTemplate extends Equatable {
  const ItemTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.triggerType,
    required this.defaultInterval,
    required this.unitLabel,
    required this.defaultTechSpec,
    this.defaultSparePart,
  });

  final String id;
  final String name;
  final MaintenanceCategory category;
  final TriggerType triggerType;
  final int defaultInterval;
  final String unitLabel;
  final String defaultTechSpec;
  final String? defaultSparePart;

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        triggerType,
        defaultInterval,
        unitLabel,
        defaultTechSpec,
        defaultSparePart,
      ];
}

abstract final class ItemTemplateCatalog {
  static const List<ItemTemplate> popular = [
    ItemTemplate(
      id: 'tpl_ac',
      name: 'Cuci AC Ruang Tamu',
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.time,
      defaultInterval: 90,
      unitLabel: 'hari',
      defaultTechSpec: 'Cuci evaporator indoor/outdoor & cek tekanan freon',
    ),
    ItemTemplate(
      id: 'tpl_motor_oil',
      name: 'Ganti Oli Motor',
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.usage,
      defaultInterval: 2000,
      unitLabel: 'km',
      defaultTechSpec: 'Tipe oli: SAE 10W-40 Sintetik • Kapasitas 0.8L',
      defaultSparePart: 'Oli Mesin Motor 10W-40',
    ),
    ItemTemplate(
      id: 'tpl_water_filter',
      name: 'Ganti Filter Air RO',
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.usage,
      defaultInterval: 1000,
      unitLabel: 'liter',
      defaultTechSpec: 'Ukuran filter: 10 inch • Sedimen PP 5 mikron',
      defaultSparePart: 'Cartridge Filter Air 10 inch',
    ),
    ItemTemplate(
      id: 'tpl_fridge',
      name: 'Bersihkan Kondensor Kulkas',
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.time,
      defaultInterval: 180,
      unitLabel: 'hari',
      defaultTechSpec: 'Bersihkan debu kisi belakang & cek karet seal pintu',
    ),
    ItemTemplate(
      id: 'tpl_aquarium',
      name: 'Kuras Akuarium',
      category: MaintenanceCategory.hobby,
      triggerType: TriggerType.time,
      defaultInterval: 7,
      unitLabel: 'hari',
      defaultTechSpec: 'Ganti 30% air + antiklorin & bilas media filter',
      defaultSparePart: 'Cairan Antiklorin Akuarium',
    ),
    ItemTemplate(
      id: 'tpl_plant',
      name: 'Pupuk Tanaman Hias',
      category: MaintenanceCategory.hobby,
      triggerType: TriggerType.time,
      defaultInterval: 14,
      unitLabel: 'hari',
      defaultTechSpec: 'Pupuk organik/NPK cair dosis ringan pagi hari',
      defaultSparePart: 'Pupuk Cair Tanaman',
    ),
    ItemTemplate(
      id: 'tpl_toothbrush',
      name: 'Ganti Sikat Gigi',
      category: MaintenanceCategory.personalHealth,
      triggerType: TriggerType.time,
      defaultInterval: 90,
      unitLabel: 'hari',
      defaultTechSpec: 'Kepala sikat bulu halus (soft)',
      defaultSparePart: 'Sikat Gigi Soft Baru',
    ),
    ItemTemplate(
      id: 'tpl_vitamin',
      name: 'Minum Vitamin Harian',
      category: MaintenanceCategory.personalHealth,
      triggerType: TriggerType.time,
      defaultInterval: 1,
      unitLabel: 'hari',
      defaultTechSpec: '1 kapsul setelah sarapan pagi',
      defaultSparePart: 'Suplemen Vitamin Harian',
    ),
  ];
}

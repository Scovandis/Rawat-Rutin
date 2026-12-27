import 'package:equatable/equatable.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

/// Saran interval & kategori lokal berbasis kamus kata kunci (tanpa AI cloud).
class IntervalSuggestion extends Equatable {
  const IntervalSuggestion({
    required this.id,
    required this.keywords,
    required this.category,
    required this.triggerType,
    required this.intervalValue,
    required this.unitCode,
    required this.titleId,
    required this.titleEn,
    required this.techSpecId,
    required this.techSpecEn,
    this.sparePartId,
    this.sparePartEn,
  });

  final String id;
  final List<String> keywords;
  final MaintenanceCategory category;
  final TriggerType triggerType;
  final int intervalValue;

  /// `'hari'`, `'km'`, atau `'liter'` (diterjemahkan di presentation).
  final String unitCode;
  final String titleId;
  final String titleEn;
  final String techSpecId;
  final String techSpecEn;
  final String? sparePartId;
  final String? sparePartEn;

  String localizedTitle(String languageCode) =>
      languageCode == 'en' ? titleEn : titleId;

  String localizedTechSpec(String languageCode) =>
      languageCode == 'en' ? techSpecEn : techSpecId;

  String? localizedSparePart(String languageCode) =>
      languageCode == 'en' ? sparePartEn : sparePartId;

  @override
  List<Object?> get props => <Object?>[
        id,
        keywords,
        category,
        triggerType,
        intervalValue,
        unitCode,
      ];
}

class IntervalSuggestionEngine {
  const IntervalSuggestionEngine._();

  static const List<IntervalSuggestion> rules = <IntervalSuggestion>[
    IntervalSuggestion(
      id: 'sug_car_oil',
      keywords: <String>['oli mobil', 'car oil', 'engine oil car'],
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.usage,
      intervalValue: 5000,
      unitCode: 'km',
      titleId: 'Ganti Oli Mobil (tiap 5.000 km)',
      titleEn: 'Car Engine Oil (every 5,000 km)',
      techSpecId: 'Oli mesin + filter oli tiap 5.000–10.000 km atau 6 bulan.',
      techSpecEn: 'Engine oil & filter every 5,000–10,000 km or 6 months.',
      sparePartId: 'Oli Mesin & Filter Oli',
      sparePartEn: 'Engine Oil & Oil Filter',
    ),
    IntervalSuggestion(
      id: 'sug_motor_oil',
      keywords: <String>['oli', 'ganti oli', 'oil change', 'motor oil'],
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.usage,
      intervalValue: 2000,
      unitCode: 'km',
      titleId: 'Ganti Oli Motor (tiap 2.000 km)',
      titleEn: 'Motorbike Oil (every 2,000 km)',
      techSpecId: 'SAE 10W-40 / sesuai buku servis motor.',
      techSpecEn: 'SAE 10W-40 / per owner manual.',
      sparePartId: 'Oli Mesin 0.8L–1L',
      sparePartEn: 'Engine Oil 0.8L–1L',
    ),
    IntervalSuggestion(
      id: 'sug_ro_filter',
      keywords: <String>['filter air', 'filter ro', 'ro', 'water filter'],
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.usage,
      intervalValue: 1000,
      unitCode: 'liter',
      titleId: 'Cartridge Filter Air RO (tiap 1.000 liter)',
      titleEn: 'RO Water Filter Cartridge (every 1,000 L)',
      techSpecId: 'Sedimen PP 5 mikron + Carbon Block 10 inch.',
      techSpecEn: '5-micron PP sediment + 10-inch carbon block.',
      sparePartId: 'Cartridge Filter Air 10 inch',
      sparePartEn: '10-inch Water Filter Cartridge',
    ),
    IntervalSuggestion(
      id: 'sug_water_pump',
      keywords: <String>['pompa air', 'pompa', 'jet pump', 'water pump'],
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.time,
      intervalValue: 180,
      unitCode: 'hari',
      titleId: 'Servis Pompa Air (tiap 180 hari)',
      titleEn: 'Water Pump Check (every 180 days)',
      techSpecId: 'Cek otomatis pressure switch, seal mechanical & tabung angin.',
      techSpecEn: 'Inspect pressure switch, mechanical seal & pressure tank.',
    ),
    IntervalSuggestion(
      id: 'sug_ac',
      keywords: <String>['ac', 'air conditioner', 'cuci ac', 'freon'],
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.time,
      intervalValue: 90,
      unitCode: 'hari',
      titleId: 'Cuci Besar AC (tiap 90 hari)',
      titleEn: 'AC Deep Clean (every 90 days)',
      techSpecId: 'Cuci indoor evaporator, outdoor & cek tekanan freon.',
      techSpecEn: 'Clean indoor evaporator, outdoor unit & refrigerant pressure.',
    ),
    IntervalSuggestion(
      id: 'sug_tire',
      keywords: <String>['ban', 'tire', 'spooring', 'tekanan angin'],
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.time,
      intervalValue: 14,
      unitCode: 'hari',
      titleId: 'Cek Tekanan Angin Ban (tiap 14 hari)',
      titleEn: 'Check Tire Pressure (every 14 days)',
      techSpecId: 'Ukur saat ban dingin sebelum perjalanan jauh.',
      techSpecEn: 'Measure while cold before long trips.',
    ),
    IntervalSuggestion(
      id: 'sug_chain',
      keywords: <String>['rantai', 'chain', 'gear'],
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.usage,
      intervalValue: 500,
      unitCode: 'km',
      titleId: 'Lumas Rantai / Gear (tiap 500 km)',
      titleEn: 'Clean & Lube Chain (every 500 km)',
      techSpecId: 'Bersihkan kerak lalu semprot chain lube.',
      techSpecEn: 'Degrease chain and apply chain lube.',
      sparePartId: 'Chain Lube',
      sparePartEn: 'Chain Lube',
    ),
    IntervalSuggestion(
      id: 'sug_aquarium',
      keywords: <String>['akuarium', 'aquarium', 'ikan', 'filter ikan'],
      category: MaintenanceCategory.hobby,
      triggerType: TriggerType.time,
      intervalValue: 7,
      unitCode: 'hari',
      titleId: 'Ganti Air Akuarium 25% (tiap 7 hari)',
      titleEn: 'Aquarium 25% Water Change (every 7 days)',
      techSpecId: 'Siphon dasar akuarium & tambahkan anti-klorin.',
      techSpecEn: 'Siphon substrate & dose dechlorinator.',
      sparePartId: 'Obat Anti-Klorin',
      sparePartEn: 'Water Conditioner / Dechlorinator',
    ),
    IntervalSuggestion(
      id: 'sug_power_tools',
      keywords: <String>['gerinda', 'bor', 'gergaji', 'drill', 'grinder', 'perkakas'],
      category: MaintenanceCategory.powerTools,
      triggerType: TriggerType.time,
      intervalValue: 30,
      unitCode: 'hari',
      titleId: 'Bersihkan Perkakas Listrik (tiap 30 hari)',
      titleEn: 'Power Tool Dust & Cord Check (every 30 days)',
      techSpecId: 'Tiup debu ventilasi, cek kabel & cek carbon brush tiap 6 bulan.',
      techSpecEn: 'Blow out vents, inspect cord & check carbon brushes every 6 months.',
    ),
    IntervalSuggestion(
      id: 'sug_fridge',
      keywords: <String>['kulkas', 'freezer', 'fridge', 'chiller'],
      category: MaintenanceCategory.homeElectronics,
      triggerType: TriggerType.time,
      intervalValue: 180,
      unitCode: 'hari',
      titleId: 'Bersihkan Kondensor Kulkas (tiap 180 hari)',
      titleEn: 'Clean Fridge Coils & Gasket (every 180 days)',
      techSpecId: 'Sikat debu koil belakang & lap karet pintu.',
      techSpecEn: 'Brush dust off condenser coils & wipe door seals.',
    ),
    IntervalSuggestion(
      id: 'sug_battery_ups',
      keywords: <String>['aki', 'accu', 'ups', 'baterai'],
      category: MaintenanceCategory.vehicle,
      triggerType: TriggerType.time,
      intervalValue: 180,
      unitCode: 'hari',
      titleId: 'Cek Tegangan Aki / UPS (tiap 180 hari)',
      titleEn: 'Battery / UPS Health Check (every 180 days)',
      techSpecId: 'Cek voltase beban, bersihkan terminal dari kerak oksidasi.',
      techSpecEn: 'Check voltage under load & clean terminals.',
    ),
  ];

  /// Mengembalikan hingga [limit] saran berdasarkan kata kunci nama barang (cocok parsial huruf kecil).
  static List<IntervalSuggestion> suggest(String query, {int limit = 3}) {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 2) {
      return const <IntervalSuggestion>[];
    }

    final scored = <({IntervalSuggestion item, int score})>[];
    for (final rule in rules) {
      var bestKeywordLen = 0;
      for (final kw in rule.keywords) {
        if (normalized.contains(kw)) {
          if (kw.length > bestKeywordLen) {
            bestKeywordLen = kw.length;
          }
        }
      }
      if (bestKeywordLen > 0) {
        // Kata kunci lebih panjang & lebih spesifik (mis. "oli mobil") mendapat prioritas lebih tinggi.
        scored.add((item: rule, score: bestKeywordLen * 10));
      } else {
        // Cocokkan prefix awal kata untuk mengetik cepat (mis. "akua" -> "akuarium").
        final prefixMatch = rule.keywords.any(
          (kw) => kw.startsWith(normalized) || normalized.split(' ').any((w) => w.length >= 3 && kw.contains(w)),
        );
        if (prefixMatch) {
          scored.add((item: rule, score: normalized.length));
        }
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(limit).map((e) => e.item).toList(growable: false);
  }
}

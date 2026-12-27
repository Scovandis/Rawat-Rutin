import 'package:equatable/equatable.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class MaintenanceItem extends Equatable {
  const MaintenanceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.scope,
    required this.triggerType,
    required this.intervalValue,
    required this.unitLabel,
    required this.lastCompletedAt,
    this.assigneeName,
    this.lastCompletedMeter = 0,
    this.currentMeter = 0,
    this.techSpecNote = '',
    this.sparePartName,
    this.snoozedUntil,
    this.assetId,
  });

  final String id;
  final String name;
  final MaintenanceCategory category;
  final MaintenanceScope scope;
  final String? assigneeName;
  final TriggerType triggerType;

  /// Interval siklus (misal: 90 untuk 90 hari, atau 2000 untuk 2.000 km).
  final int intervalValue;

  /// Satuan siklus ('hari', 'km', 'liter', dsb.).
  final String unitLabel;

  /// Tanggal aktual pengerjaan terakhir (acuan Interval-Based Reset).
  final DateTime lastCompletedAt;

  /// Angka odometer/meter saat servis terakhir (untuk TriggerType.usage).
  final int lastCompletedMeter;

  /// Angka odometer/meter terkini yang dicatat pengguna.
  final int currentMeter;

  /// Catatan spesifikasi teknis barang (misal: 'Ukuran filter: 10 inch, Oli 10W-40').
  final String techSpecNote;

  /// Nama sparepart/bahan habis pakai untuk masuk otomatis ke Daftar Belanja (H-7 / <=25%).
  final String? sparePartName;

  /// Tanggal tunda pengingat (Snooze 1-3 hari) bila pengguna sedang sibuk.
  final DateTime? snoozedUntil;

  /// ID Aset induk opsional untuk mengelompokkan beberapa jadwal ke 1 Kartu Identitas Aset.
  final String? assetId;

  /// Target angka meter servis berikutnya untuk item berbasis penggunaan.
  int get targetMeter => lastCompletedMeter + intervalValue;

  /// Tanggal jatuh tempo murni berdasarkan tanggal aktual pengerjaan terakhir.
  DateTime get rawNextDueDate {
    final normalizedStart = DateTime(
      lastCompletedAt.year,
      lastCompletedAt.month,
      lastCompletedAt.day,
    );
    return normalizedStart.add(Duration(days: intervalValue));
  }

  /// Tanggal efektif jatuh tempo (memperhitungkan Snooze jika lebih akhir).
  DateTime get effectiveDueDate {
    final base = rawNextDueDate;
    if (snoozedUntil != null && snoozedUntil!.isAfter(base)) {
      return DateTime(
        snoozedUntil!.year,
        snoozedUntil!.month,
        snoozedUntil!.day,
      );
    }
    return base;
  }

  /// Rasio kondisi barang 0.0 (0% - Waktunya servis) s.d. 1.0 (100% - Baru dirawat).
  double healthRatio(DateTime now) {
    if (intervalValue <= 0) {
      return 0;
    }
    return switch (triggerType) {
      TriggerType.time => _calculateTimeRatio(now),
      TriggerType.usage => _calculateUsageRatio(),
    };
  }

  double _calculateTimeRatio(DateTime now) {
    final startDay = DateTime(
      lastCompletedAt.year,
      lastCompletedAt.month,
      lastCompletedAt.day,
    );
    final currentDay = DateTime(now.year, now.month, now.day);
    final dueDay = effectiveDueDate;
    final totalSpanDays = dueDay.difference(startDay).inDays;
    if (totalSpanDays <= 0) {
      return 0;
    }
    final elapsedDays = currentDay.difference(startDay).inDays;
    if (elapsedDays <= 0) {
      return 1;
    }
    return (1.0 - (elapsedDays / totalSpanDays)).clamp(0.0, 1.0);
  }

  double _calculateUsageRatio() {
    final used = currentMeter - lastCompletedMeter;
    if (used <= 0) {
      return 1;
    }
    return (1.0 - (used / intervalValue)).clamp(0.0, 1.0);
  }

  /// Sisa hari (untuk time) atau sisa meter/angka (untuk usage). Nilai negatif berarti lewat jadwal.
  int remainingUnits(DateTime now) {
    return switch (triggerType) {
      TriggerType.time => effectiveDueDate
          .difference(DateTime(now.year, now.month, now.day))
          .inDays,
      TriggerType.usage => targetMeter - currentMeter,
    };
  }

  bool isOverdue(DateTime now) => remainingUnits(now) < 0;

  HealthLevel healthLevel(DateTime now) {
    if (isOverdue(now)) {
      return HealthLevel.critical;
    }
    final ratio = healthRatio(now);
    if (ratio <= 0.20) {
      return HealthLevel.critical;
    }
    if (ratio <= 0.45) {
      return HealthLevel.soon;
    }
    return HealthLevel.safe;
  }

  /// Menentukan apakah item butuh persiapan beli sparepart:
  /// - Time-based: H-7 dan kondisi sudah tidak aman (<= 45% atau overdue) agar siklus <= 7 hari tidak selalu aktif.
  /// - Usage-based: kondisi <= 25% atau overdue.
  bool needsSparePartPurchase(DateTime now) {
    final part = sparePartName?.trim();
    if (part == null || part.isEmpty) {
      return false;
    }
    if (isOverdue(now)) {
      return true;
    }
    if (triggerType == TriggerType.time) {
      return remainingUnits(now) <= 7 && healthRatio(now) <= 0.45;
    }
    return healthRatio(now) <= 0.25;
  }

  MaintenanceItem copyWith({
    String? id,
    String? name,
    MaintenanceCategory? category,
    MaintenanceScope? scope,
    String? assigneeName,
    bool clearAssignee = false,
    TriggerType? triggerType,
    int? intervalValue,
    String? unitLabel,
    DateTime? lastCompletedAt,
    int? lastCompletedMeter,
    int? currentMeter,
    String? techSpecNote,
    String? sparePartName,
    bool clearSparePart = false,
    DateTime? snoozedUntil,
    bool clearSnooze = false,
    String? assetId,
    bool clearAsset = false,
  }) {
    return MaintenanceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      scope: scope ?? this.scope,
      assigneeName: clearAssignee ? null : (assigneeName ?? this.assigneeName),
      triggerType: triggerType ?? this.triggerType,
      intervalValue: intervalValue ?? this.intervalValue,
      unitLabel: unitLabel ?? this.unitLabel,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
      lastCompletedMeter: lastCompletedMeter ?? this.lastCompletedMeter,
      currentMeter: currentMeter ?? this.currentMeter,
      techSpecNote: techSpecNote ?? this.techSpecNote,
      sparePartName:
          clearSparePart ? null : (sparePartName ?? this.sparePartName),
      snoozedUntil: clearSnooze ? null : (snoozedUntil ?? this.snoozedUntil),
      assetId: clearAsset ? null : (assetId ?? this.assetId),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        scope,
        assigneeName,
        triggerType,
        intervalValue,
        unitLabel,
        lastCompletedAt,
        lastCompletedMeter,
        currentMeter,
        techSpecNote,
        sparePartName,
        snoozedUntil,
        assetId,
      ];
}

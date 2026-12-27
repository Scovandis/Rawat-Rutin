import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/repositories/asset_repository.dart';
import 'package:rawat/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/settings/domain/repositories/settings_repository.dart';
import 'package:rawat/features/shopping/domain/entities/shopping_entry.dart';

/// Repository in-memory murni (bebas dart:io & dart:ffi) untuk @Preview dan Widget Test.
class InMemoryMaintenanceRepository implements MaintenanceRepository {
  InMemoryMaintenanceRepository({
    List<MaintenanceItem>? initialItems,
    List<MaintenanceLog>? initialLogs,
  }) : _items = List<MaintenanceItem>.of(initialItems ?? samplePreviewItems()),
       _logs = List<MaintenanceLog>.of(initialLogs ?? samplePreviewLogs());

  final List<MaintenanceItem> _items;
  final List<MaintenanceLog> _logs;
  int _counter = 100;

  static List<MaintenanceItem> samplePreviewItems() {
    return <MaintenanceItem>[
      MaintenanceItem(
        id: 'seed_cuci_ac',
        name: 'Cuci AC Ruang Tamu',
        category: MaintenanceCategory.homeElectronics,
        scope: MaintenanceScope.personal,
        triggerType: TriggerType.time,
        intervalValue: 90,
        unitLabel: 'hari',
        lastCompletedAt: DateTime(2026, 9, 24),
        techSpecNote: 'AC 1 PK Inverter • Teknisi Pak Budi (WA: 0812-3456-7890)',
      ),
      MaintenanceItem(
        id: 'seed_oli_motor',
        name: 'Ganti Oli Motor Harian',
        category: MaintenanceCategory.vehicle,
        scope: MaintenanceScope.personal,
        triggerType: TriggerType.usage,
        intervalValue: 2000,
        unitLabel: 'km',
        lastCompletedAt: DateTime(2026, 10, 10),
        lastCompletedMeter: 12000,
        currentMeter: 13700,
        techSpecNote: 'Tipe oli: SAE 10W-40 Sintetik • 0.8L',
        sparePartName: 'Oli Mesin SAE 10W-40 (0.8L)',
      ),
      MaintenanceItem(
        id: 'seed_filter_ro',
        name: 'Ganti Filter Air RO Dapur',
        category: MaintenanceCategory.homeElectronics,
        scope: MaintenanceScope.household,
        assigneeName: 'Istri',
        triggerType: TriggerType.usage,
        intervalValue: 1000,
        unitLabel: 'liter',
        lastCompletedAt: DateTime(2026, 10, 20),
        lastCompletedMeter: 4000,
        currentMeter: 4620,
        techSpecNote: 'Ukuran filter: 10 inch • Sedimen PP 5 mikron',
        sparePartName: 'Cartridge Filter Air 10 inch',
      ),
      MaintenanceItem(
        id: 'seed_token_listrik',
        name: 'Isi Token Listrik Utama',
        category: MaintenanceCategory.homeElectronics,
        scope: MaintenanceScope.household,
        assigneeName: 'Andri',
        triggerType: TriggerType.time,
        intervalValue: 30,
        unitLabel: 'hari',
        lastCompletedAt: DateTime(2026, 11, 18),
        techSpecNote: 'ID Pelanggan PLN: 54120099881',
      ),
    ];
  }

  static List<MaintenanceLog> samplePreviewLogs() {
    return <MaintenanceLog>[
      MaintenanceLog(
        id: 'log_1',
        itemId: 'seed_cuci_ac',
        completedAt: DateTime(2026, 9, 24),
        note: 'Cuci steam indoor + outdoor oleh Pak Budi, freon aman.',
        previousLastCompletedAt: DateTime(2026, 6, 25),
      ),
    ];
  }

  @override
  Future<Result<List<MaintenanceItem>>> getAllItems() async {
    return Success(List<MaintenanceItem>.unmodifiable(_items));
  }

  @override
  Future<Result<MaintenanceItem>> getItemById(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) {
      return const Error(
      DatabaseFailure(
        'Barang tidak ditemukan.',
        code: FailureCode.itemNotFound,
      ),
    );
    }
    return Success(_items[index]);
  }

  @override
  Future<Result<List<MaintenanceLog>>> getLogsForItem(String itemId) async {
    final matching = _logs.where((l) => l.itemId == itemId).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return Success(matching);
  }

  @override
  Future<Result<List<MaintenanceLog>>> getAllLogs() async {
    final sorted = List<MaintenanceLog>.of(_logs)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return Success(sorted);
  }

  @override
  Future<Result<MaintenanceItem>> saveItem(MaintenanceItem item) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index == -1) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
    return Success(item);
  }

  @override
  Future<Result<List<MaintenanceItem>>> saveMultipleItems(
    List<MaintenanceItem> items,
  ) async {
    for (final item in items) {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index == -1) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
    }
    return Success(List<MaintenanceItem>.unmodifiable(items));
  }

  @override
  Future<Result<void>> deleteItem(String id) async {
    _items.removeWhere((e) => e.id == id);
    _logs.removeWhere((l) => l.itemId == id);
    return const Success(null);
  }

  @override
  Future<Result<(MaintenanceItem, MaintenanceLog)>> completeToday({
    required String itemId,
    required DateTime completedAt,
    int? meterReading,
    String note = '',
    int? costAmount,
  }) async {
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index == -1) {
      return const Error(
      DatabaseFailure(
        'Barang tidak ditemukan.',
        code: FailureCode.itemNotFound,
      ),
    );
    }
    final old = _items[index];
    final resolvedMeter = meterReading ?? old.currentMeter;
    _counter++;
    final log = MaintenanceLog(
      id: 'mem_log_$_counter',
      itemId: itemId,
      completedAt: completedAt,
      meterReading: old.triggerType == TriggerType.usage ? resolvedMeter : null,
      note: note,
      previousLastCompletedAt: old.lastCompletedAt,
      previousLastCompletedMeter: old.lastCompletedMeter,
      costAmount: costAmount,
      dueAtCompletion: old.effectiveDueDate,
      wasSnoozed: old.snoozedUntil != null,
    );
    final updated = old.copyWith(
      lastCompletedAt: completedAt,
      lastCompletedMeter:
          old.triggerType == TriggerType.usage ? resolvedMeter : 0,
      currentMeter: old.triggerType == TriggerType.usage ? resolvedMeter : 0,
      clearSnooze: true,
    );
    _items[index] = updated;
    _logs.insert(0, log);
    return Success((updated, log));
  }

  @override
  Future<Result<MaintenanceItem>> undoCompletion(MaintenanceLog log) async {
    final index = _items.indexWhere((e) => e.id == log.itemId);
    if (index == -1) {
      return const Error(
      DatabaseFailure(
        'Barang tidak ditemukan.',
        code: FailureCode.itemNotFound,
      ),
    );
    }
    final current = _items[index];
    final restored = current.copyWith(
      lastCompletedAt: log.previousLastCompletedAt,
      lastCompletedMeter: log.previousLastCompletedMeter,
    );
    _items[index] = restored;
    _logs.removeWhere((l) => l.id == log.id);
    return Success(restored);
  }

  @override
  Future<Result<MaintenanceLog>> updateLogNote({
    required String logId,
    required String note,
    int? costAmount,
    bool clearCost = false,
  }) async {
    final index = _logs.indexWhere((l) => l.id == logId);
    if (index == -1) {
      return const Error(
        DatabaseFailure(
          'Riwayat tidak ditemukan.',
          code: FailureCode.logNotFound,
        ),
      );
    }
    final updated = _logs[index].copyWith(
      note: note,
      costAmount: costAmount,
      clearCostAmount: clearCost,
    );
    _logs[index] = updated;
    return Success(updated);
  }

  @override
  Future<Result<MaintenanceItem>> updateCurrentMeter({
    required String itemId,
    required int currentMeter,
  }) async {
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index == -1) {
      return const Error(
      DatabaseFailure(
        'Barang tidak ditemukan.',
        code: FailureCode.itemNotFound,
      ),
    );
    }
    final updated = _items[index].copyWith(currentMeter: currentMeter);
    _items[index] = updated;
    return Success(updated);
  }

  @override
  Future<Result<MaintenanceItem>> snoozeItem({
    required String itemId,
    required DateTime snoozedUntil,
  }) async {
    final index = _items.indexWhere((e) => e.id == itemId);
    if (index == -1) {
      return const Error(
      DatabaseFailure(
        'Barang tidak ditemukan.',
        code: FailureCode.itemNotFound,
      ),
    );
    }
    final updated = _items[index].copyWith(snoozedUntil: snoozedUntil);
    _items[index] = updated;
    return Success(updated);
  }
}

class InMemoryReminderScheduler implements MaintenanceReminderScheduler {
  const InMemoryReminderScheduler();

  @override
  void setPreferredLanguageCode(String? languageCode) {}

  @override
  Future<void> cancelForItem(String itemId) async {}

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {}

  @override
  Future<void> scheduleWarrantyForAsset(AssetIdentity asset) async {}

  @override
  Future<void> cancelWarrantyForAsset(String assetId) async {}

  @override
  Future<void> reconcileAll(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  }) async {}

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<bool> scheduleSampleItemReminder(
    MaintenanceItem item, {
    Duration delay = const Duration(seconds: 5),
  }) async =>
      true;

  @override
  Future<int> pendingCount() async => 6;
}

class InMemoryShoppingRepository implements ShoppingRepository {
  final Set<String> _purchased = <String>{};

  @override
  Future<Result<Set<String>>> getPurchasedItemIds() async {
    return Success(Set<String>.unmodifiable(_purchased));
  }

  @override
  Future<Result<void>> togglePurchased({
    required String itemId,
    required bool isPurchased,
  }) async {
    if (isPurchased) {
      _purchased.add(itemId);
    } else {
      _purchased.remove(itemId);
    }
    return const Success(null);
  }
}

class InMemoryBackupRepository implements BackupRepository {
  @override
  Future<Result<(String, BackupSummary)>> exportBackupJson(DateTime now) async {
    return Success((
      '{\n  "app": "RawatRutin",\n  "schema_version": 1,\n  "items": []\n}',
      BackupSummary(exportedAt: now, itemCount: 4, logCount: 1),
    ));
  }

  @override
  Future<Result<BackupSummary>> importBackupJson(
    String jsonPayload, {
    RestoreConflictMode mode = RestoreConflictMode.overwrite,
  }) async {
    return Success(
      BackupSummary(exportedAt: DateTime(2026, 11, 25), itemCount: 4, logCount: 1),
    );
  }
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._savedLocaleCode]);

  String? _savedLocaleCode;

  @override
  Future<String?> getSavedLocaleCode() async => _savedLocaleCode;

  @override
  Future<void> saveLocaleCode(String? languageCode) async {
    _savedLocaleCode = languageCode;
  }

  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> getValue(String key) async => _values[key];

  @override
  Future<void> saveValue(String key, String? value) async {
    if (value == null || value.trim().isEmpty) {
      _values.remove(key);
    } else {
      _values[key] = value.trim();
    }
  }
}

class InMemoryAssetRepository implements AssetRepository {
  InMemoryAssetRepository([List<AssetIdentity>? initialAssets])
      : _assets = List<AssetIdentity>.of(initialAssets ?? const <AssetIdentity>[]);

  final List<AssetIdentity> _assets;

  @override
  Future<Result<List<AssetIdentity>>> getAllAssets() async {
    return Success(List<AssetIdentity>.unmodifiable(_assets));
  }

  @override
  Future<Result<AssetIdentity>> getAssetById(String id) async {
    final found = _assets.where((a) => a.id == id).firstOrNull;
    if (found == null) {
      return const Error(
        DatabaseFailure(
          'Aset tidak ditemukan.',
          code: FailureCode.itemNotFound,
        ),
      );
    }
    return Success(found);
  }

  @override
  Future<Result<AssetIdentity>> saveAsset(AssetIdentity asset) async {
    final index = _assets.indexWhere((a) => a.id == asset.id);
    if (index == -1) {
      _assets.add(asset);
    } else {
      _assets[index] = asset;
    }
    return Success(asset);
  }

  @override
  Future<Result<void>> deleteAsset(String id) async {
    _assets.removeWhere((a) => a.id == id);
    return const Success(null);
  }
}

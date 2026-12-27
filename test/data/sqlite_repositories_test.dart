import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/data/datasources/asset_local_datasource.dart';
import 'package:rawat/features/maintenance/data/datasources/maintenance_local_datasource.dart';
import 'package:rawat/features/maintenance/data/repositories/asset_repository_impl.dart';
import 'package:rawat/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/settings/data/repositories/backup_repository_impl.dart';
import 'package:rawat/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/shopping/data/repositories/shopping_repository_impl.dart';

class _RecordingReminderScheduler implements MaintenanceReminderScheduler {
  final List<List<MaintenanceItem>> reconciledBatches =
      <List<MaintenanceItem>>[];
  final List<List<AssetIdentity>> reconciledAssetBatches =
      <List<AssetIdentity>>[];
  final List<String> scheduledItemIds = <String>[];
  final List<String> cancelledItemIds = <String>[];
  final List<String> scheduledWarrantyAssetIds = <String>[];
  final List<String> cancelledWarrantyAssetIds = <String>[];
  String? preferredLanguageCode;

  @override
  void setPreferredLanguageCode(String? languageCode) {
    preferredLanguageCode = languageCode;
  }

  @override
  Future<void> cancelForItem(String itemId) async {
    cancelledItemIds.add(itemId);
  }

  @override
  Future<void> scheduleWarrantyForAsset(AssetIdentity asset) async {
    scheduledWarrantyAssetIds.add(asset.id);
  }

  @override
  Future<void> cancelWarrantyForAsset(String assetId) async {
    cancelledWarrantyAssetIds.add(assetId);
  }

  @override
  Future<void> reconcileAll(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  }) async {
    reconciledBatches.add(List<MaintenanceItem>.unmodifiable(items));
    reconciledAssetBatches.add(List<AssetIdentity>.unmodifiable(assets));
  }

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {
    scheduledItemIds.add(item.id);
  }

  @override
  Future<bool> sendTestNotification() async => true;

  @override
  Future<bool> scheduleSampleItemReminder(
    MaintenanceItem item, {
    Duration delay = const Duration(seconds: 5),
  }) async =>
      true;

  @override
  Future<int> pendingCount() async => scheduledItemIds.length;
}

AppDatabase _createInMemoryDb() => AppDatabase(NativeDatabase.memory());

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SQLite In-Memory Data Layer — Maintenance, Shopping & Settings', () {
    late AppDatabase db;
    late MaintenanceRepositoryImpl maintenanceRepo;
    late ShoppingRepositoryImpl shoppingRepo;
    late SettingsRepositoryImpl settingsRepo;

    setUp(() {
      db = _createInMemoryDb();
      maintenanceRepo = MaintenanceRepositoryImpl(
        MaintenanceLocalDataSource(db),
      );
      shoppingRepo = ShoppingRepositoryImpl(db);
      settingsRepo = SettingsRepositoryImpl(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'completeToday menyimpan log, mereset snooze & shopping_checks, lalu undoCompletion mengembalikan state awal',
      () async {
        // 1. Pastikan seed awal termuat (5 barang)
        final initialRes = await maintenanceRepo.getAllItems();
        expect(initialRes.isSuccess, isTrue);
        final initialItems =
            (initialRes as Success<List<MaintenanceItem>>).data;
        expect(initialItems.length, 5);

        final oliBeforeRes = await maintenanceRepo.getItemById(
          'seed_oli_motor',
        );
        final oliBefore = (oliBeforeRes as Success<MaintenanceItem>).data;
        final originalCompletedAt = oliBefore.lastCompletedAt;
        final originalMeter = oliBefore.lastCompletedMeter;

        // 2. Pasang snooze & centang daftar belanja sebelum diselesaikan
        final snoozeTarget = DateTime(2026, 12, 5);
        await maintenanceRepo.snoozeItem(
          itemId: oliBefore.id,
          snoozedUntil: snoozeTarget,
        );
        await shoppingRepo.togglePurchased(
          itemId: oliBefore.id,
          isPurchased: true,
        );

        final purchasedBefore =
            (await shoppingRepo.getPurchasedItemIds() as Success<Set<String>>)
                .data;
        expect(purchasedBefore.contains(oliBefore.id), isTrue);

        // 3. Eksekusi completeToday dengan angka odometer baru
        final completedAt = DateTime(2026, 11, 28, 10, 15);
        final completeRes = await maintenanceRepo.completeToday(
          itemId: oliBefore.id,
          completedAt: completedAt,
          meterReading: 14100,
          note: 'Ganti oli mesin + ring baut tap',
        );

        expect(completeRes.isSuccess, isTrue);
        final (completedItem, createdLog) =
            (completeRes as Success<(MaintenanceItem, MaintenanceLog)>).data;

        expect(completedItem.lastCompletedAt, completedAt);
        expect(completedItem.lastCompletedMeter, 14100);
        expect(completedItem.currentMeter, 14100);
        expect(completedItem.snoozedUntil, isNull);
        expect(createdLog.meterReading, 14100);
        expect(createdLog.previousLastCompletedAt, originalCompletedAt);
        expect(createdLog.previousLastCompletedMeter, originalMeter);

        // Checklist belanja wajib otomatis direset untuk siklus berikutnya
        final purchasedAfterComplete =
            (await shoppingRepo.getPurchasedItemIds() as Success<Set<String>>)
                .data;
        expect(purchasedAfterComplete.contains(oliBefore.id), isFalse);

        final noteWithCostRes = await maintenanceRepo.updateLogNote(
          logId: createdLog.id,
          note: 'Ganti oli mesin SAE 10W-40',
          costAmount: 95000,
        );
        expect(noteWithCostRes.isSuccess, isTrue);
        var logsAfterNote =
            (await maintenanceRepo.getLogsForItem(oliBefore.id)
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfterNote.first.costAmount, 95000);

        final preserveCostRes = await maintenanceRepo.updateLogNote(
          logId: createdLog.id,
          note: 'Ganti oli mesin SAE 10W-40 penuh',
        );
        expect(preserveCostRes.isSuccess, isTrue);
        logsAfterNote =
            (await maintenanceRepo.getLogsForItem(oliBefore.id)
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfterNote.first.note, 'Ganti oli mesin SAE 10W-40 penuh');
        expect(logsAfterNote.first.costAmount, 95000);

        final clearCostRes = await maintenanceRepo.updateLogNote(
          logId: createdLog.id,
          note: 'Tanpa biaya tercatat',
          clearCost: true,
        );
        expect(clearCostRes.isSuccess, isTrue);
        logsAfterNote =
            (await maintenanceRepo.getLogsForItem(oliBefore.id)
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfterNote.first.costAmount, isNull);

        // 5. Eksekusi undoCompletion -> wajib mengembalikan tanggal & meter lama + menghapus log
        final undoRes = await maintenanceRepo.undoCompletion(createdLog);
        expect(undoRes.isSuccess, isTrue);

        final oliRestored =
            (await maintenanceRepo.getItemById(oliBefore.id)
                    as Success<MaintenanceItem>)
                .data;
        expect(oliRestored.lastCompletedAt, originalCompletedAt);
        expect(oliRestored.lastCompletedMeter, originalMeter);

        final logsAfterUndo =
            (await maintenanceRepo.getLogsForItem(oliBefore.id)
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfterUndo.where((l) => l.id == createdLog.id), isEmpty);
      },
    );

    test(
      'deleteItem menghapus barang beserta riwayat log dan status shopping_checks secara bersih',
      () async {
        await shoppingRepo.togglePurchased(
          itemId: 'seed_cuci_ac',
          isPurchased: true,
        );

        final logsBefore =
            (await maintenanceRepo.getLogsForItem('seed_cuci_ac')
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsBefore, isNotEmpty);

        final delRes = await maintenanceRepo.deleteItem('seed_cuci_ac');
        expect(delRes.isSuccess, isTrue);

        final itemAfter = await maintenanceRepo.getItemById('seed_cuci_ac');
        expect(itemAfter.isError, isTrue);

        final logsAfter =
            (await maintenanceRepo.getLogsForItem('seed_cuci_ac')
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfter, isEmpty);

        final purchasedAfter =
            (await shoppingRepo.getPurchasedItemIds() as Success<Set<String>>)
                .data;
        expect(purchasedAfter.contains('seed_cuci_ac'), isFalse);
      },
    );

    test(
      'SettingsRepositoryImpl menyimpan, mengubah, dan menghapus preferensi bahasa di tabel app_settings',
      () async {
        expect(await settingsRepo.getSavedLocaleCode(), isNull);

        await settingsRepo.saveLocaleCode('en');
        expect(await settingsRepo.getSavedLocaleCode(), 'en');

        await settingsRepo.saveLocaleCode('id');
        expect(await settingsRepo.getSavedLocaleCode(), 'id');

        await settingsRepo.saveLocaleCode(null);
        expect(await settingsRepo.getSavedLocaleCode(), isNull);
      },
    );

    test(
      'SettingsRepositoryImpl menyimpan preferensi bebas per key tanpa mengganggu locale',
      () async {
        await settingsRepo.saveLocaleCode('en');
        expect(await settingsRepo.getValue('dashboard_scope'), isNull);

        await settingsRepo.saveValue('dashboard_scope', 'household');
        await settingsRepo.saveValue('dashboard_status', 'critical');
        expect(await settingsRepo.getValue('dashboard_scope'), 'household');
        expect(await settingsRepo.getValue('dashboard_status'), 'critical');

        await settingsRepo.saveValue('dashboard_status', null);
        expect(await settingsRepo.getValue('dashboard_status'), isNull);
        expect(await settingsRepo.getSavedLocaleCode(), 'en');
      },
    );
  });

  group('SQLite In-Memory Data Layer — Backup & Restore JSON Integrity', () {
    late AppDatabase sourceDb;
    late AppDatabase targetDb;

    setUp(() {
      sourceDb = _createInMemoryDb();
      targetDb = _createInMemoryDb();
    });

    tearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    test(
      'exportBackupJson -> importBackupJson memulihkan items, logs, dan shopping_checks 100% identik tanpa menghapus app_settings serta merekonsiliasi alarm pasca-commit',
      () async {
        final sourceMaintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(sourceDb),
        );
        final sourceShopRepo = ShoppingRepositoryImpl(sourceDb);
        final sourceBackupRepo = BackupRepositoryImpl(sourceDb);

        // Tambahkan 1 barang baru, 1 log penyelesaian, dan 1 centang belanja di sourceDb
        final customItem = MaintenanceItem(
          id: 'custom_genset_1',
          name: 'Panaskan Genset Rumah',
          category: MaintenanceCategory.homeElectronics,
          scope: MaintenanceScope.household,
          assigneeName: 'Andri',
          triggerType: TriggerType.time,
          intervalValue: 14,
          unitLabel: 'hari',
          lastCompletedAt: DateTime(2026, 11, 20),
          techSpecNote: 'Bensin RON 92 stabilkan 10 menit',
          sparePartName: 'Stabilizer Bensin',
        );
        await sourceMaintRepo.saveItem(customItem);
        await sourceMaintRepo.completeToday(
          itemId: customItem.id,
          completedAt: DateTime(2026, 11, 28, 8),
          note: 'Tegangan normal 220V',
        );
        await sourceShopRepo.togglePurchased(
          itemId: 'seed_oli_motor',
          isPurchased: true,
        );

        final exportTime = DateTime(2026, 11, 28, 17, 30);
        final exportRes = await sourceBackupRepo.exportBackupJson(exportTime);
        expect(exportRes.isSuccess, isTrue);
        final (jsonPayload, exportSummary) =
            (exportRes as Success<(String, BackupSummary)>).data;

        // 5 seed items + 1 custom = 6 items; 1 seed log + 1 custom log = 2 logs
        expect(exportSummary.itemCount, 6);
        expect(exportSummary.logCount, 2);

        // Siapkan targetDb dengan preferensi bahasa aktif & modifikasi data lama
        final targetSettingsRepo = SettingsRepositoryImpl(targetDb);
        await targetSettingsRepo.saveLocaleCode('en');

        final targetMaintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(targetDb),
        );
        await targetMaintRepo.deleteItem('seed_oli_motor');

        final schedulerSpy = _RecordingReminderScheduler();
        final targetBackupRepo = BackupRepositoryImpl(targetDb, schedulerSpy);
        final targetShopRepo = ShoppingRepositoryImpl(targetDb);

        final importRes = await targetBackupRepo.importBackupJson(jsonPayload);
        expect(
          importRes.isSuccess,
          isTrue,
          reason: importRes is Error<BackupSummary>
              ? '${importRes.failure.message} (code: ${importRes.failure.code}, cause: ${importRes.failure.cause})'
              : null,
        );
        final importSummary = (importRes as Success<BackupSummary>).data;
        expect(importSummary.itemCount, 6);
        expect(importSummary.logCount, 2);
        expect(importSummary.exportedAt, exportTime);

        // Verifikasi seluruh data di targetDb identik dengan sourceDb
        final restoredItems =
            (await targetMaintRepo.getAllItems()
                    as Success<List<MaintenanceItem>>)
                .data;
        expect(restoredItems.length, 6);

        final restoredCustom =
            (await targetMaintRepo.getItemById('custom_genset_1')
                    as Success<MaintenanceItem>)
                .data;
        expect(restoredCustom.name, 'Panaskan Genset Rumah');
        expect(restoredCustom.assigneeName, 'Andri');

        final restoredLogs =
            (await targetMaintRepo.getLogsForItem('custom_genset_1')
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(restoredLogs.length, 1);
        expect(restoredLogs.first.note, 'Tegangan normal 220V');

        final restoredPurchased =
            (await targetShopRepo.getPurchasedItemIds() as Success<Set<String>>)
                .data;
        expect(restoredPurchased, equals(<String>{'seed_oli_motor'}));

        // Preferensi bahasa perangkat di app_settings tetap terjaga
        expect(await targetSettingsRepo.getSavedLocaleCode(), 'en');

        // Verifikasi rekonsiliasi pengingat terpanggil tepat 1x dengan 6 item yang dipulihkan
        expect(schedulerSpy.reconciledBatches.length, 1);
        expect(schedulerSpy.reconciledBatches.first.length, 6);
      },
    );

    test(
      'importBackupJson menolak payload korup/tidak valid tanpa menghapus data lama di SQLite (Zero Data Loss)',
      () async {
        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(sourceDb),
        );
        final shopRepo = ShoppingRepositoryImpl(sourceDb);
        final schedulerSpy = _RecordingReminderScheduler();
        final backupRepo = BackupRepositoryImpl(sourceDb, schedulerSpy);

        await shopRepo.togglePurchased(
          itemId: 'seed_akuarium',
          isPurchased: true,
        );

        final invalidPayloads = <(String payload, FailureCode expectedCode)>[
          ('   ', FailureCode.backupEmpty),
          ('{invalid_json', FailureCode.backupMalformedJson),
          (
            '{"app":"AplikasiLain","schema_version":1,"items":[]}',
            FailureCode.backupWrongApp,
          ),
          (
            '{"app":"RawatRutin","schema_version":99,"items":[]}',
            FailureCode.backupUnsupportedSchema,
          ),
          (
            '''
            {
              "app": "RawatRutin",
              "schema_version": 1,
              "items": [
                {
                  "id": "rusak_1",
                  "name": "Barang Rusak",
                  "category": "vehicle",
                  "scope": "personal",
                  "trigger_type": "time",
                  "interval_value": 0,
                  "unit_label": "hari",
                  "last_completed_at_ms": 1700000000000
                }
              ]
            }
            ''',
            FailureCode.backupCorruptColumns,
          ),
          (
            '''
            {
              "app": "RawatRutin",
              "schema_version": 2,
              "items": [
                {
                  "id": "dup_1",
                  "name": "Barang A",
                  "category": "vehicle",
                  "scope": "personal",
                  "trigger_type": "time",
                  "interval_value": 30,
                  "unit_label": "hari",
                  "last_completed_at_ms": 1700000000000
                },
                {
                  "id": "dup_1",
                  "name": "Barang B",
                  "category": "vehicle",
                  "scope": "personal",
                  "trigger_type": "time",
                  "interval_value": 30,
                  "unit_label": "hari",
                  "last_completed_at_ms": 1700000000000
                }
              ]
            }
            ''',
            FailureCode.backupInvalidEntry,
          ),
          (
            '''
            {
              "app": "RawatRutin",
              "schema_version": 2,
              "items": [
                {
                  "id": "bad_type_item",
                  "name": "Barang Opsional Rusak",
                  "category": "vehicle",
                  "scope": "personal",
                  "assignee_name": 123,
                  "trigger_type": "time",
                  "interval_value": 30,
                  "unit_label": "hari",
                  "last_completed_at_ms": 1700000000000
                }
              ]
            }
            ''',
            FailureCode.backupCorruptColumns,
          ),
        ];

        for (final (badPayload, expectedCode) in invalidPayloads) {
          final res = await backupRepo.importBackupJson(badPayload);
          expect(
            res.isError,
            isTrue,
            reason: 'Payload buruk harus ditolak: $badPayload',
          );
          final failure = (res as Error<BackupSummary>).failure;
          expect(failure.code, expectedCode);
        }

        // Pastikan tidak ada pemanggilan reconcileAll pada impor yang gagal
        expect(schedulerSpy.reconciledBatches, isEmpty);

        // Pastikan seluruh 5 item awal, seed log, dan shopping_checks tetap utuh 100%
        final itemsStillIntact =
            (await maintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(itemsStillIntact.length, 5);

        final acLogsStillIntact =
            (await maintRepo.getLogsForItem('seed_cuci_ac')
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(acLogsStillIntact.length, 1);

        final purchasedStillIntact =
            (await shopRepo.getPurchasedItemIds() as Success<Set<String>>).data;
        expect(purchasedStillIntact.contains('seed_akuarium'), isTrue);
      },
    );

    test(
      'AppDatabase memisahkan seed dev (5 item) vs prod (bersih) dan seedSampleDataIfEmpty bersifat idempoten (BL-02)',
      () async {
        final prodDb = AppDatabase(NativeDatabase.memory(), false);
        addTearDown(prodDb.close);
        final prodMaintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(prodDb),
        );

        final emptyItems =
            (await prodMaintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(emptyItems, isEmpty);

        // Muat contoh secara eksplisit (mengembalikan true) lalu ulangi (idempoten: false)
        expect(await prodDb.seedSampleDataIfEmpty(), isTrue);
        expect(await prodDb.seedSampleDataIfEmpty(), isFalse);

        final loadedItems =
            (await prodMaintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(loadedItems.length, 5);

        final devDb = AppDatabase(NativeDatabase.memory(), true);
        addTearDown(devDb.close);
        final devMaintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(devDb),
        );
        final devItems =
            (await devMaintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(devItems.length, 5);
      },
    );

    test(
      'importBackupJson memigrasi cadangan skema v1 lama ke skema v2 secara aman dan menolak versi > v2 (BL-05)',
      () async {
        final db = _createInMemoryDb();
        addTearDown(db.close);
        final schedulerSpy = _RecordingReminderScheduler();
        final backupRepo = BackupRepositoryImpl(db, schedulerSpy);
        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(db),
        );

        // Ekspor terbaru menggunakan schema_version v2
        final exportRes = await backupRepo.exportBackupJson(
          DateTime(2026, 11, 29, 9),
        );
        expect(exportRes.isSuccess, isTrue);
        final exportedJson =
            (exportRes as Success<(String, BackupSummary)>).data.$1;
        expect(
          exportedJson,
          contains('"schema_version": ${BackupRepositoryImpl.currentSchemaVersion}'),
        );

        // Payload minimal skema v1 tanpa logs/shopping_checks & field opsional v1
        const legacyV1Payload = '''
        {
          "app": "RawatRutin",
          "schema_version": 1,
          "exported_at_ms": 1795842000000,
          "items": [
            {
              "id": "legacy_item_1",
              "name": "Pompa Kolam Koi",
              "category": "hobby",
              "scope": "personal",
              "trigger_type": "time",
              "interval_value": 14,
              "unit_label": "hari",
              "last_completed_at_ms": 1795000000000
            }
          ]
        }
        ''';

        final importRes = await backupRepo.importBackupJson(legacyV1Payload);
        expect(importRes.isSuccess, isTrue);
        final summary = (importRes as Success<BackupSummary>).data;
        expect(summary.itemCount, 1);
        expect(summary.logCount, 0);

        final items =
            (await maintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(items.length, 1);
        expect(items.single.id, 'legacy_item_1');
        expect(items.single.techSpecNote, '');
        expect(schedulerSpy.reconciledBatches.length, 1);
      },
    );

    test(
      'importBackupJson melewati log bertipe opsional rusak tanpa melempar TypeError (RISK-1.1)',
      () async {
        final schedulerSpy = _RecordingReminderScheduler();
        final backupRepo = BackupRepositoryImpl(sourceDb, schedulerSpy);
        const badLogNotePayload = '''
        {
          "app": "RawatRutin",
          "schema_version": 2,
          "items": [
            {
              "id": "ok_item",
              "name": "Barang Valid",
              "category": "vehicle",
              "scope": "personal",
              "trigger_type": "time",
              "interval_value": 30,
              "unit_label": "hari",
              "last_completed_at_ms": 1700000000000
            }
          ],
          "logs": [
            {
              "id": "bad_log",
              "item_id": "ok_item",
              "completed_at_ms": 1700000000000,
              "note": 999,
              "previous_last_completed_at_ms": 1690000000000
            }
          ]
        }
        ''';

        final importRes = await backupRepo.importBackupJson(badLogNotePayload);
        expect(importRes.isSuccess, isTrue);
        final summary = (importRes as Success<BackupSummary>).data;
        expect(summary.itemCount, 1);
        expect(summary.logCount, 0);
      },
    );

    test(
      'AssetRepositoryImpl, costAmount/wasSnoozed log persistence & backup v3 roundtrip berjalan akurat',
      () async {
        final assetRepo = AssetRepositoryImpl(AssetLocalDataSource(sourceDb));
        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(sourceDb),
        );
        final backupRepo = BackupRepositoryImpl(sourceDb);

        final asset = AssetIdentity(
          id: 'asset_mobil_1',
          name: 'Mobil Harian',
          category: MaintenanceCategory.vehicle,
          brandModel: 'Toyota Avanza',
          storageLocation: 'Garasi',
          customSpecs: const <AssetSpecEntry>[
            AssetSpecEntry(label: 'Tekanan Ban Depan', value: '32 psi'),
          ],
          purchasePrice: 230000000,
          warrantyExpiresAt: DateTime(2027, 6, 1),
        );
        expect((await assetRepo.saveAsset(asset)).isSuccess, isTrue);

        final item = MaintenanceItem(
          id: 'mobil_oli_1',
          name: 'Ganti Oli Mesin',
          category: MaintenanceCategory.vehicle,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 180,
          unitLabel: 'hari',
          lastCompletedAt: DateTime(2026, 6, 1),
          assetId: asset.id,
        );
        expect((await maintRepo.saveItem(item)).isSuccess, isTrue);
        await maintRepo.snoozeItem(
          itemId: item.id,
          snoozedUntil: DateTime(2026, 12, 5),
        );

        final completeRes = await maintRepo.completeToday(
          itemId: item.id,
          completedAt: DateTime(2026, 12, 2),
          note: 'Oli 0W-20 + filter',
          costAmount: 475000,
        );
        expect(completeRes.isSuccess, isTrue);
        final (_, createdLog) =
            (completeRes as Success<(MaintenanceItem, MaintenanceLog)>).data;
        expect(createdLog.costAmount, 475000);
        expect(createdLog.wasSnoozed, isTrue);
        expect(createdLog.dueAtCompletion, DateTime(2026, 12, 5));

        final exportRes = await backupRepo.exportBackupJson(
          DateTime(2026, 12, 2, 12),
        );
        expect(exportRes.isSuccess, isTrue);
        final (payload, exportSummary) =
            (exportRes as Success<(String, BackupSummary)>).data;
        expect(exportSummary.assetCount, 1);

        final targetAssetRepo = AssetRepositoryImpl(
          AssetLocalDataSource(targetDb),
        );
        final targetBackupRepo = BackupRepositoryImpl(targetDb);
        final importRes = await targetBackupRepo.importBackupJson(payload);
        expect(importRes.isSuccess, isTrue);
        final restoredAsset =
            (await targetAssetRepo.getAssetById(asset.id)
                    as Success<AssetIdentity>)
                .data;
        expect(restoredAsset.brandModel, 'Toyota Avanza');
        expect(restoredAsset.customSpecs.single.value, '32 psi');
      },
    );

    test(
      'AppDatabase memigrasi tabel skema v2 ke v3 secara aman tanpa kehilangan data lama',
      () async {
        final executor = NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
              CREATE TABLE maintenance_items (
                id TEXT PRIMARY KEY NOT NULL,
                name TEXT NOT NULL,
                category TEXT NOT NULL,
                scope TEXT NOT NULL,
                assignee_name TEXT,
                trigger_type TEXT NOT NULL,
                interval_value INTEGER NOT NULL,
                unit_label TEXT NOT NULL,
                last_completed_at_ms INTEGER NOT NULL,
                last_completed_meter INTEGER NOT NULL DEFAULT 0,
                current_meter INTEGER NOT NULL DEFAULT 0,
                tech_spec_note TEXT NOT NULL DEFAULT '',
                spare_part_name TEXT,
                snoozed_until_ms INTEGER
              )
            ''');
            rawDb.execute('''
              CREATE TABLE maintenance_logs (
                id TEXT PRIMARY KEY NOT NULL,
                item_id TEXT NOT NULL,
                completed_at_ms INTEGER NOT NULL,
                meter_reading INTEGER,
                note TEXT NOT NULL DEFAULT '',
                previous_last_completed_at_ms INTEGER NOT NULL,
                previous_last_completed_meter INTEGER NOT NULL DEFAULT 0
              )
            ''');
            rawDb.execute('''
              CREATE TABLE shopping_checks (
                item_id TEXT PRIMARY KEY NOT NULL,
                is_purchased INTEGER NOT NULL DEFAULT 0
              )
            ''');
            rawDb.execute('''
              CREATE TABLE app_settings (
                key TEXT PRIMARY KEY NOT NULL,
                value TEXT
              )
            ''');
            rawDb.execute('''
              INSERT INTO maintenance_items (
                id, name, category, scope, trigger_type, interval_value,
                unit_label, last_completed_at_ms
              ) VALUES ('v2_item', 'Item Lama v2', 'vehicle', 'personal', 'time', 30, 'hari', 1795000000000)
            ''');
            rawDb.execute('PRAGMA user_version = 2');
          },
        );

        final upgradedDb = AppDatabase(executor, false);
        addTearDown(upgradedDb.close);

        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(upgradedDb),
        );
        final migratedItems =
            (await maintRepo.getAllItems() as Success<List<MaintenanceItem>>)
                .data;
        expect(migratedItems.length, 1);
        expect(migratedItems.single.name, 'Item Lama v2');
        expect(migratedItems.single.assetId, isNull);

        final itemCols = await upgradedDb
            .customSelect('PRAGMA table_info(maintenance_items)')
            .get();
        final logCols = await upgradedDb
            .customSelect('PRAGMA table_info(maintenance_logs)')
            .get();
        final assetCols =
            await upgradedDb.customSelect('PRAGMA table_info(assets)').get();
        expect(
          itemCols.any((r) => r.read<String>('name') == 'asset_id'),
          isTrue,
        );
        expect(
          logCols.any((r) => r.read<String>('name') == 'cost_amount'),
          isTrue,
        );
        expect(
          logCols.any((r) => r.read<String>('name') == 'was_snoozed'),
          isTrue,
        );
        expect(
          assetCols.any((r) => r.read<String>('name') == 'warranty_expires_at_ms'),
          isTrue,
        );
      },
    );

    test(
      'importBackupJson dengan RestoreConflictMode.merge menggabungkan item baru tanpa menimpa data lokal yang sudah ada',
      () async {
        final targetMaint = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(targetDb),
        );
        final localExtra = MaintenanceItem(
          id: 'local_only_1',
          name: 'Lokal Eksklusif',
          category: MaintenanceCategory.powerTools,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 30,
          unitLabel: 'hari',
          lastCompletedAt: DateTime(2026, 12, 1),
        );
        await targetMaint.saveItem(localExtra);

        final schedulerSpy = _RecordingReminderScheduler();
        final backupRepo = BackupRepositoryImpl(targetDb, schedulerSpy);
        const incomingJson = '''
        {
          "app": "RawatRutin",
          "schema_version": 3,
          "items": [
            {
              "id": "local_only_1",
              "name": "Versi Cadangan Jangan Menimpa",
              "category": "vehicle",
              "scope": "personal",
              "trigger_type": "time",
              "interval_value": 15,
              "unit_label": "hari",
              "last_completed_at_ms": 1700000000000
            },
            {
              "id": "merged_new_2",
              "name": "Item Baru Hasil Gabung",
              "category": "hobby",
              "scope": "personal",
              "trigger_type": "time",
              "interval_value": 14,
              "unit_label": "hari",
              "last_completed_at_ms": 1795000000000
            }
          ]
        }
        ''';

        final res = await backupRepo.importBackupJson(
          incomingJson,
          mode: RestoreConflictMode.merge,
        );
        expect(res.isSuccess, isTrue);

        final existingKept =
            (await targetMaint.getItemById('local_only_1')
                    as Success<MaintenanceItem>)
                .data;
        expect(existingKept.name, 'Lokal Eksklusif');

        final newlyAdded =
            (await targetMaint.getItemById('merged_new_2')
                    as Success<MaintenanceItem>)
                .data;
        expect(newlyAdded.name, 'Item Baru Hasil Gabung');

        expect(schedulerSpy.reconciledBatches.single.length, 7);
      },
    );
  });

  group('SQLite Schema Migration (onUpgrade v1 -> v3 & v2 -> v3 lanjutan)', () {
    void createV1SchemaAndSeed(void Function(String sql) execute) {
      execute('''
        CREATE TABLE maintenance_items (
          id TEXT PRIMARY KEY NOT NULL,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          scope TEXT NOT NULL,
          assignee_name TEXT,
          trigger_type TEXT NOT NULL,
          interval_value INTEGER NOT NULL,
          unit_label TEXT NOT NULL,
          last_completed_at_ms INTEGER NOT NULL,
          last_completed_meter INTEGER NOT NULL DEFAULT 0,
          current_meter INTEGER NOT NULL DEFAULT 0,
          tech_spec_note TEXT NOT NULL DEFAULT '',
          spare_part_name TEXT,
          snoozed_until_ms INTEGER
        )
      ''');
      execute('''
        CREATE TABLE maintenance_logs (
          id TEXT PRIMARY KEY NOT NULL,
          item_id TEXT NOT NULL,
          completed_at_ms INTEGER NOT NULL,
          meter_reading INTEGER,
          note TEXT NOT NULL DEFAULT '',
          previous_last_completed_at_ms INTEGER NOT NULL,
          previous_last_completed_meter INTEGER NOT NULL DEFAULT 0,
          FOREIGN KEY (item_id) REFERENCES maintenance_items(id) ON DELETE CASCADE
        )
      ''');
      execute('''
        CREATE TABLE shopping_checks (
          item_id TEXT PRIMARY KEY NOT NULL,
          is_purchased INTEGER NOT NULL DEFAULT 0
        )
      ''');
      execute('''
        INSERT INTO maintenance_items (
          id, name, category, scope, assignee_name, trigger_type,
          interval_value, unit_label, last_completed_at_ms,
          last_completed_meter, current_meter, tech_spec_note,
          spare_part_name, snoozed_until_ms
        ) VALUES (
          'legacy_v1_ac', 'Cuci AC Lama', 'homeElectronics', 'personal',
          NULL, 'time', 90, 'hari', 1790000000000, 0, 0,
          'AC 1 PK', 'Filter AC', NULL
        )
      ''');
      execute('''
        INSERT INTO maintenance_logs (
          id, item_id, completed_at_ms, meter_reading, note,
          previous_last_completed_at_ms, previous_last_completed_meter
        ) VALUES (
          'legacy_v1_log', 'legacy_v1_ac', 1790000000000, NULL,
          'Servis versi 1', 1782000000000, 0
        )
      ''');
      execute('''
        INSERT INTO shopping_checks (item_id, is_purchased)
        VALUES ('legacy_v1_ac', 1)
      ''');
    }

    test(
      'Migrasi DB v1 -> v3 membuat app_settings, assets, & kolom baru tanpa menghilangkan data lama',
      () async {
        final db = AppDatabase(
          NativeDatabase.memory(
            setup: (rawDb) {
              createV1SchemaAndSeed(rawDb.execute);
              rawDb.execute('PRAGMA user_version = 1');
            },
          ),
          false,
        );
        addTearDown(db.close);

        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(db),
        );
        final assetRepo = AssetRepositoryImpl(AssetLocalDataSource(db));
        final settingsRepo = SettingsRepositoryImpl(db);
        final shoppingRepo = ShoppingRepositoryImpl(db);

        final versionRows = await db.customSelect('PRAGMA user_version').get();
        expect(versionRows.single.read<int>('user_version'), 3);

        final itemRes = await maintRepo.getItemById('legacy_v1_ac');
        expect(itemRes.isSuccess, isTrue);
        final item = (itemRes as Success<MaintenanceItem>).data;
        expect(item.name, 'Cuci AC Lama');
        expect(item.assetId, isNull);

        final logsRes = await maintRepo.getLogsForItem('legacy_v1_ac');
        expect(logsRes.isSuccess, isTrue);
        final oldLog = (logsRes as Success<List<MaintenanceLog>>).data.single;
        expect(oldLog.note, 'Servis versi 1');
        expect(oldLog.costAmount, isNull);
        expect(oldLog.wasSnoozed, isFalse);

        final purchased =
            (await shoppingRepo.getPurchasedItemIds() as Success<Set<String>>)
                .data;
        expect(purchased, equals(<String>{'legacy_v1_ac'}));

        await settingsRepo.saveLocaleCode('id');
        expect(await settingsRepo.getSavedLocaleCode(), 'id');

        const newAsset = AssetIdentity(
          id: 'asset_ac_1',
          name: 'AC Kamar Utama',
          category: MaintenanceCategory.homeElectronics,
          brandModel: 'Daikin 1 PK',
        );
        expect((await assetRepo.saveAsset(newAsset)).isSuccess, isTrue);

        final completeRes = await maintRepo.completeToday(
          itemId: 'legacy_v1_ac',
          completedAt: DateTime(2026, 12, 20),
          note: 'Pasca migrasi v3',
          costAmount: 85000,
        );
        expect(completeRes.isSuccess, isTrue);
        final (_, newLog) =
            (completeRes as Success<(MaintenanceItem, MaintenanceLog)>).data;
        expect(newLog.costAmount, 85000);
      },
    );

    test(
      'Migrasi DB v2 -> v3 menjaga app_settings & riwayat v2 serta mendukung kolom aset/biaya v3',
      () async {
        final db = AppDatabase(
          NativeDatabase.memory(
            setup: (rawDb) {
              createV1SchemaAndSeed(rawDb.execute);
              rawDb.execute('''
                CREATE TABLE app_settings (
                  key TEXT PRIMARY KEY NOT NULL,
                  value TEXT
                )
              ''');
              rawDb.execute('''
                INSERT INTO app_settings (key, value)
                VALUES ('app_locale', 'en')
              ''');
              rawDb.execute('PRAGMA user_version = 2');
            },
          ),
          false,
        );
        addTearDown(db.close);

        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(db),
        );
        final assetRepo = AssetRepositoryImpl(AssetLocalDataSource(db));
        final settingsRepo = SettingsRepositoryImpl(db);

        final versionRows = await db.customSelect('PRAGMA user_version').get();
        expect(versionRows.single.read<int>('user_version'), 3);
        expect(await settingsRepo.getSavedLocaleCode(), 'en');

        final oldItem =
            (await maintRepo.getItemById('legacy_v1_ac')
                    as Success<MaintenanceItem>)
                .data;
        expect(oldItem.sparePartName, 'Filter AC');

        const linkedAsset = AssetIdentity(
          id: 'asset_ac_v2',
          name: 'AC Ruang Tamu',
          category: MaintenanceCategory.homeElectronics,
        );
        expect((await assetRepo.saveAsset(linkedAsset)).isSuccess, isTrue);
        expect(
          (await maintRepo.saveItem(
            oldItem.copyWith(assetId: linkedAsset.id),
          ))
              .isSuccess,
          isTrue,
        );

        final updatedItem =
            (await maintRepo.getItemById('legacy_v1_ac')
                    as Success<MaintenanceItem>)
                .data;
        expect(updatedItem.assetId, 'asset_ac_v2');
      },
    );

    test(
      'Migrasi DB v2 -> v3 bersifat idempoten saat tabel assets / kolom asset_id sudah ada',
      () async {
        final db = AppDatabase(
          NativeDatabase.memory(
            setup: (rawDb) {
              createV1SchemaAndSeed(rawDb.execute);
              rawDb.execute('''
                CREATE TABLE app_settings (
                  key TEXT PRIMARY KEY NOT NULL,
                  value TEXT
                )
              ''');
              rawDb.execute('''
                CREATE TABLE assets (
                  id TEXT PRIMARY KEY NOT NULL,
                  name TEXT NOT NULL,
                  category TEXT NOT NULL,
                  brand_model TEXT NOT NULL DEFAULT '',
                  storage_location TEXT NOT NULL DEFAULT '',
                  photo_path TEXT,
                  custom_specs_json TEXT NOT NULL DEFAULT '[]',
                  purchase_date_ms INTEGER,
                  purchase_price INTEGER,
                  vendor_name TEXT NOT NULL DEFAULT '',
                  serial_number TEXT NOT NULL DEFAULT '',
                  warranty_expires_at_ms INTEGER,
                  receipt_photo_path TEXT
                )
              ''');
              rawDb.execute(
                'ALTER TABLE maintenance_items ADD COLUMN asset_id TEXT',
              );
              rawDb.execute('PRAGMA user_version = 2');
            },
          ),
          false,
        );
        addTearDown(db.close);

        final maintRepo = MaintenanceRepositoryImpl(
          MaintenanceLocalDataSource(db),
        );
        await maintRepo.snoozeItem(
          itemId: 'legacy_v1_ac',
          snoozedUntil: DateTime(2026, 12, 25),
        );
        final completeRes = await maintRepo.completeToday(
          itemId: 'legacy_v1_ac',
          completedAt: DateTime(2026, 12, 22),
          costAmount: 120000,
        );
        expect(completeRes.isSuccess, isTrue);
        final (_, log) =
            (completeRes as Success<(MaintenanceItem, MaintenanceLog)>).data;
        expect(log.costAmount, 120000);
        expect(log.dueAtCompletion, DateTime(2026, 12, 25));
        expect(log.wasSnoozed, isTrue);
      },
    );
  });
}

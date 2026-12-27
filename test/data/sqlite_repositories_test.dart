import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/data/datasources/maintenance_local_datasource.dart';
import 'package:rawat/features/maintenance/data/repositories/maintenance_repository_impl.dart';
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
  final List<String> scheduledItemIds = <String>[];
  final List<String> cancelledItemIds = <String>[];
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
  Future<void> reconcileAll(List<MaintenanceItem> items) async {
    reconciledBatches.add(List<MaintenanceItem>.unmodifiable(items));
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

        // 4. Verifikasi updateLogNote tersimpan ke SQLite
        final noteUpdateRes = await maintenanceRepo.updateLogNote(
          logId: createdLog.id,
          note: 'Ganti oli mesin SAE 10W-40 penuh',
        );
        expect(noteUpdateRes.isSuccess, isTrue);
        final logsAfterNote =
            (await maintenanceRepo.getLogsForItem(oliBefore.id)
                    as Success<List<MaintenanceLog>>)
                .data;
        expect(logsAfterNote.first.note, 'Ganti oli mesin SAE 10W-40 penuh');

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
  });
}

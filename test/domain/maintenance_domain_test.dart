import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/services/media_service.dart';
import 'package:rawat/core/services/notification_service.dart';
import 'package:rawat/core/services/widget_sync_service.dart';
import 'package:rawat/features/maintenance/data/datasources/template_pack_datasource.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/template_pack.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/services/interval_suggestion_engine.dart';
import 'package:rawat/features/maintenance/domain/services/receipt_parser.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';

void main() {
  group('Interval-Based Reset & Dual Trigger Domain Rules', () {
    test(
      'Time-Based: terlambat 14 hari lalu Selesai Hari Ini menggeser siklus 90 hari dari tanggal aktual pengerjaan',
      () async {
        // Jadwal awal: terakhir cuci 10 Agu 2026 (interval 90 hari -> jatuh tempo lama 8 Nov 2026)
        final acItem = MaintenanceItem(
          id: 'ac_1',
          name: 'Cuci AC Ruang Tamu',
          category: MaintenanceCategory.homeElectronics,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 90,
          unitLabel: 'hari',
          lastCompletedAt: DateTime(2026, 8, 10),
        );

        // Pengguna terlambat 14 hari (baru dikerjakan 22 Nov 2026)
        final actualCompletionDate = DateTime(2026, 11, 22);
        expect(acItem.isOverdue(actualCompletionDate), isTrue);
        expect(acItem.healthRatio(actualCompletionDate), 0.0);

        final repo = InMemoryMaintenanceRepository(
          initialItems: <MaintenanceItem>[acItem],
          initialLogs: const <MaintenanceLog>[],
        );
        final completeUseCase = CompleteMaintenanceToday(
          repo,
          const InMemoryReminderScheduler(),
        );

        final res = await completeUseCase(
          itemId: 'ac_1',
          completedAt: actualCompletionDate,
          note: 'Cuci oleh Pak Budi',
        );

        expect(res.isSuccess, isTrue);
        final (updatedItem, createdLog) =
            (res as Success<(MaintenanceItem, MaintenanceLog)>).data;

        // Health kembali 100% dan jadwal berikutnya 90 hari dari 22 Nov 2026 (= 20 Feb 2027)
        expect(updatedItem.healthRatio(actualCompletionDate), 1.0);
        expect(updatedItem.effectiveDueDate, DateTime(2027, 2, 20));
        expect(createdLog.note, 'Cuci oleh Pak Budi');

        // Verifikasi 1-Tap Undo mengembalikan jadwal lama secara utuh
        final undoRes = await repo.undoCompletion(createdLog);
        expect(undoRes.isSuccess, isTrue);
        final restored = (undoRes as Success<MaintenanceItem>).data;
        expect(restored.lastCompletedAt, DateTime(2026, 8, 10));
      },
    );

    test(
      'Usage/Meter-Based: menghitung sisa liter, validasi meter mundur, dan reset target baru',
      () async {
        final filterItem = MaintenanceItem(
          id: 'ro_1',
          name: 'Ganti Filter Air RO',
          category: MaintenanceCategory.homeElectronics,
          scope: MaintenanceScope.household,
          triggerType: TriggerType.usage,
          intervalValue: 1000,
          unitLabel: 'liter',
          lastCompletedAt: DateTime(2026, 10, 20),
          lastCompletedMeter: 4000,
          currentMeter: 4620,
          sparePartName: 'Cartridge RO 10 inch',
        );

        final now = DateTime(2026, 11, 25);
        expect(filterItem.targetMeter, 5000);
        expect(filterItem.remainingUnits(now), 380);
        expect(filterItem.healthRatio(now), closeTo(0.38, 0.001));
        expect(filterItem.healthLevel(now), HealthLevel.soon);

        final repo = InMemoryMaintenanceRepository(
          initialItems: <MaintenanceItem>[filterItem],
          initialLogs: const <MaintenanceLog>[],
        );
        final updateMeterUseCase = UpdateUsageMeter(repo);

        // Angka meter lebih kecil dari servis terakhir wajib ditolak
        final invalidRes = await updateMeterUseCase(
          item: filterItem,
          newMeterReading: 3900,
        );
        expect(invalidRes.isError, isTrue);

        // Update ke 4800 liter -> sisa 200 liter (20% -> Kritis & otomatis masuk Belanja)
        final validRes = await updateMeterUseCase(
          item: filterItem,
          newMeterReading: 4800,
        );
        final updated = (validRes as Success<MaintenanceItem>).data;
        expect(updated.healthRatio(now), closeTo(0.20, 0.001));
        expect(updated.needsSparePartPurchase(now), isTrue);
      },
    );

    test('Dashboard mengurutkan barang paling mendesak di posisi teratas', () async {
      final now = DateTime(2026, 11, 25);
      final safeItem = MaintenanceItem(
        id: 'safe_1',
        name: 'Barang Hijau Aman',
        category: MaintenanceCategory.hobby,
        scope: MaintenanceScope.personal,
        triggerType: TriggerType.time,
        intervalValue: 30,
        unitLabel: 'hari',
        lastCompletedAt: DateTime(2026, 11, 23),
      );
      final criticalItem = MaintenanceItem(
        id: 'crit_1',
        name: 'Barang Merah Kritis',
        category: MaintenanceCategory.vehicle,
        scope: MaintenanceScope.personal,
        triggerType: TriggerType.time,
        intervalValue: 30,
        unitLabel: 'hari',
        lastCompletedAt: DateTime(2026, 10, 28),
      );

      final repo = InMemoryMaintenanceRepository(
        initialItems: <MaintenanceItem>[safeItem, criticalItem],
      );
      final getSorted = GetSortedDashboardItems(repo);
      final res = await getSorted(
        now: now,
        scopeFilter: MaintenanceScope.personal,
      );

      final list = (res as Success<List<MaintenanceItem>>).data;
      expect(list.first.id, 'crit_1');
      expect(list.last.id, 'safe_1');

      final criticalOnly = getSorted.filterAndSort(
        items: <MaintenanceItem>[safeItem, criticalItem],
        now: now,
        statusFilter: HealthLevel.critical,
      );
      expect(criticalOnly.map((i) => i.id), <String>['crit_1']);

      final safeOnly = getSorted.filterAndSort(
        items: <MaintenanceItem>[safeItem, criticalItem],
        now: now,
        statusFilter: HealthLevel.safe,
      );
      expect(safeOnly.map((i) => i.id), <String>['safe_1']);

      final searched = getSorted.filterAndSort(
        items: <MaintenanceItem>[safeItem, criticalItem],
        now: now,
        searchQuery: '  merah KRITIS ',
      );
      expect(searched.map((i) => i.id), <String>['crit_1']);

      final noMatch = getSorted.filterAndSort(
        items: <MaintenanceItem>[safeItem, criticalItem],
        now: now,
        searchQuery: 'tidak-ada',
      );
      expect(noMatch, isEmpty);
    });

    test(
      'Notification ID deterministik stabil dan aman dalam batas 32-bit signed int',
      () {
        final id1 = LocalNotificationServiceImpl.deterministicBaseId(
          'seed_cuci_ac',
        );
        final id2 = LocalNotificationServiceImpl.deterministicBaseId(
          'seed_cuci_ac',
        );
        final idOther = LocalNotificationServiceImpl.deterministicBaseId(
          'seed_oli_motor',
        );

        expect(id1, equals(id2));
        expect(id1, isNot(equals(idOther)));
        expect(id1 * 2 + 1, lessThanOrEqualTo(0x7fffffff));
        expect(id1, greaterThan(0));
        expect(
          LocalNotificationServiceImpl.sampleAlarmNotificationId,
          greaterThan(1800000001),
        );
        expect(
          LocalNotificationServiceImpl.testNotificationId,
          greaterThan(1800000001),
        );
        expect(
          LocalNotificationServiceImpl.sampleAlarmNotificationId,
          isNot(equals(LocalNotificationServiceImpl.testNotificationId)),
        );
      },
    );

    test(
      'Short-cycle Time-Based (<= 7 hari) tidak langsung masuk Daftar Belanja saat masih 100% Aman',
      () {
        final today = DateTime(2026, 11, 28);
        final weeklyAquarium = MaintenanceItem(
          id: 'aq_1',
          name: 'Kuras Air Akuarium',
          category: MaintenanceCategory.hobby,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 7,
          unitLabel: 'hari',
          lastCompletedAt: today,
          sparePartName: 'Cairan Antiklorin & Bakteri Starter',
        );

        // Baru dirawat hari ini (100% Aman, sisa 7 hari) -> belum perlu belanja
        expect(weeklyAquarium.healthRatio(today), 1.0);
        expect(weeklyAquarium.needsSparePartPurchase(today), isFalse);

        // 2 hari berlalu (sisa 5 hari -> ~71% Aman) -> masih aman
        expect(
          weeklyAquarium.needsSparePartPurchase(today.add(const Duration(days: 2))),
          isFalse,
        );

        // 4 hari berlalu (sisa 3 hari -> ~43% Segera) -> masuk Daftar Belanja
        expect(
          weeklyAquarium.needsSparePartPurchase(today.add(const Duration(days: 4))),
          isTrue,
        );
      },
    );

    test(
      'Notifikasi dan Failure terlokalisasi konsisten ke bahasa Indonesia & Inggris',
      () {
        final item = MaintenanceItem(
          id: 'notif_1',
          name: 'Cuci AC',
          category: MaintenanceCategory.homeElectronics,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 90,
          unitLabel: 'hari',
          lastCompletedAt: DateTime(2026, 11, 1),
          sparePartName: 'Filter HEPA',
        );

        final idL10n = LocalNotificationServiceImpl.resolveLocalizations('id');
        final enL10n = LocalNotificationServiceImpl.resolveLocalizations('en');

        final idNotif = LocalNotificationServiceImpl.buildNotificationContent(
          item,
          idL10n,
        );
        final enNotif = LocalNotificationServiceImpl.buildNotificationContent(
          item,
          enL10n,
        );

        expect(idNotif.prep.title, 'Persiapan H-3: Cuci AC');
        expect(enNotif.prep.title, '3-Day Prep: Cuci AC');
        expect(enNotif.due.title, 'Time for Maintenance: Cuci AC');

        const failure = ValidationFailure(
          'fallback',
          code: FailureCode.validMeterBelowLast,
          params: <String, String>{'min': '12000', 'unit': 'km'},
        );
        expect(
          failure.localizedMessage(idL10n),
          contains('12000 km'),
        );
        expect(
          failure.localizedMessage(enL10n),
          'Meter reading cannot be lower than the last service (12000 km).',
        );
      },
    );

    test(
      'UndoMaintenanceCompletion menjadwalkan ulang alarm berdasarkan tanggal yang dipulihkan (RISK-3.1)',
      () async {
        final scheduledItems = <MaintenanceItem>[];
        final spyScheduler = _SpyScheduler(scheduledItems);
        final originalDate = DateTime(2026, 8, 10);
        final acItem = MaintenanceItem(
          id: 'ac_undo',
          name: 'Cuci AC',
          category: MaintenanceCategory.homeElectronics,
          scope: MaintenanceScope.personal,
          triggerType: TriggerType.time,
          intervalValue: 90,
          unitLabel: 'hari',
          lastCompletedAt: originalDate,
        );
        final repo = InMemoryMaintenanceRepository(
          initialItems: <MaintenanceItem>[acItem],
          initialLogs: const <MaintenanceLog>[],
        );
        final complete = CompleteMaintenanceToday(repo, spyScheduler);
        final undo = UndoMaintenanceCompletion(repo, spyScheduler);

        final res = await complete(
          itemId: 'ac_undo',
          completedAt: DateTime(2026, 11, 22),
        );
        final log = (res as Success<(MaintenanceItem, MaintenanceLog)>).data.$2;
        expect(scheduledItems.last.lastCompletedAt, DateTime(2026, 11, 22));

        final undoRes = await undo(log);
        expect(undoRes.isSuccess, isTrue);
        expect(scheduledItems.length, 2);
        expect(scheduledItems.last.lastCompletedAt, originalDate);
      },
    );

    test(
      'AssetIdentity menghitung sisa garansi H-30, memformat Salin Spesifikasi, & MaintenanceLog.isOnTime bekerja konsisten',
      () async {
        final now = DateTime(2026, 12, 1);
        final asset = AssetIdentity(
          id: 'asset_ac',
          name: 'AC Ruang Tamu',
          category: MaintenanceCategory.homeElectronics,
          brandModel: 'Daikin 1/2 PK Inverter',
          storageLocation: 'Ruang Tamu',
          serialNumber: 'SN-AC-991',
          warrantyExpiresAt: DateTime(2026, 12, 20),
          customSpecs: const <AssetSpecEntry>[
            AssetSpecEntry(label: 'Freon', value: 'R32'),
            AssetSpecEntry(label: 'Ukuran Pipa', value: '1/4 - 3/8'),
          ],
        );

        expect(asset.warrantyRemainingDays(now), 19);
        expect(asset.isWarrantyExpiringSoon(now), isTrue);

        final formatted = asset.formatShareableSpecs(
          categoryLabel: 'Elektronik Rumah',
          brandLabel: 'Merek / Tipe',
          locationLabel: 'Lokasi',
          serialLabel: 'No. Seri',
          warrantyLabel: 'Garansi hingga',
          formattedWarrantyDate: '20 Des 2026',
        );
        expect(formatted, contains('*AC Ruang Tamu* (Elektronik Rumah)'));
        expect(formatted, contains('Freon: R32'));
        expect(formatted, contains('Garansi hingga: 20 Des 2026'));

        final onTimeLog = MaintenanceLog(
          id: 'l_ontime',
          itemId: 'i1',
          completedAt: DateTime(2026, 12, 1),
          previousLastCompletedAt: DateTime(2026, 11, 1),
          dueAtCompletion: DateTime(2026, 12, 1),
          wasSnoozed: false,
        );
        final snoozedLog = onTimeLog.copyWith(wasSnoozed: true);
        expect(onTimeLog.isOnTime, isTrue);
        expect(snoozedLog.isOnTime, isFalse);

        final scheduled = <MaintenanceItem>[];
        final spy = _SpyScheduler(scheduled);
        final repo = InMemoryMaintenanceRepository(initialItems: const []);
        final saveBatch = SaveMaintenanceBatch(repo, spy);
        final batchRes = await saveBatch(<MaintenanceItem>[
          MaintenanceItem(
            id: 't1',
            name: 'Cek Ventilasi Gerinda',
            category: MaintenanceCategory.powerTools,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 30,
            unitLabel: 'hari',
            lastCompletedAt: now,
          ),
          MaintenanceItem(
            id: 't2',
            name: 'Beri Pelumas Gear',
            category: MaintenanceCategory.powerTools,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 90,
            unitLabel: 'hari',
            lastCompletedAt: now,
          ),
        ]);
        expect(batchRes.isSuccess, isTrue);
        expect(scheduled.length, 2);
      },
    );

    test(
      'AssetTemplatePackRepository memuat 4 paket preset JSON lokal lengkap dengan tugasnya',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        const repo = AssetTemplatePackRepository();
        final res = await repo.loadPacks();
        expect(res.isSuccess, isTrue);
        final packs = (res as Success<List<TemplatePack>>).data;
        expect(packs.length, 4);
        expect(
          packs.map((p) => p.id),
          containsAll(<String>[
            'pack_freshwater_aquarium',
            'pack_daily_car',
            'pack_home_ac',
            'pack_power_tools',
          ]),
        );
        final carPack = packs.firstWhere((p) => p.id == 'pack_daily_car');
        expect(carPack.tasks.length, 5);
        expect(carPack.localizedTitle('en'), 'Daily Car');
      },
    );

    test(
      'Garansi H-30 menghasilkan ID aman, teks ID/EN benar, dan dijadwalkan saat simpan/hapus aset',
      () async {
        final warrantyIdA = LocalNotificationServiceImpl.deterministicWarrantyId(
          'asset_ac_1',
        );
        final warrantyIdB = LocalNotificationServiceImpl.deterministicWarrantyId(
          'asset_car_1',
        );
        expect(warrantyIdA, greaterThanOrEqualTo(1850000001));
        expect(warrantyIdA, lessThanOrEqualTo(1990000000));
        expect(warrantyIdB, greaterThanOrEqualTo(1850000001));
        expect(warrantyIdB, lessThanOrEqualTo(1990000000));
        expect(warrantyIdA, isNot(equals(warrantyIdB)));
        expect(
          LocalNotificationServiceImpl.deterministicWarrantyId('asset_ac_1'),
          equals(warrantyIdA),
        );

        final asset = AssetIdentity(
          id: 'asset_ac_1',
          name: 'AC Daikin Inverter',
          category: MaintenanceCategory.homeElectronics,
          warrantyExpiresAt: DateTime(2027, 6, 15),
        );

        final idCopy = LocalNotificationServiceImpl
            .buildWarrantyNotificationContent(
              asset,
              LocalNotificationServiceImpl.resolveLocalizations('id'),
            );
        expect(idCopy.title, contains('Garansi'));
        expect(idCopy.title, contains('AC Daikin Inverter'));
        expect(idCopy.body, contains('30 hari'));

        final enCopy = LocalNotificationServiceImpl
            .buildWarrantyNotificationContent(
              asset,
              LocalNotificationServiceImpl.resolveLocalizations('en'),
            );
        expect(enCopy.title, contains('Warranty'));
        expect(enCopy.title, contains('AC Daikin Inverter'));
        expect(enCopy.body, contains('30 days'));

        final spy = _SpyWarrantyScheduler();
        final container = ProviderContainer(
          overrides: [
            assetRepositoryProvider.overrideWithValue(
              InMemoryAssetRepository(),
            ),
            reminderSchedulerProvider.overrideWithValue(spy),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(assetActionsProvider.notifier);
        final saveErr = await notifier.saveAsset(asset);
        expect(saveErr, isNull);
        expect(spy.scheduledWarrantyAssetIds, <String>['asset_ac_1']);

        final delErr = await notifier.deleteAsset(asset.id);
        expect(delErr, isNull);
        expect(spy.cancelledWarrantyAssetIds, <String>['asset_ac_1']);
      },
    );

    test(
      'IntervalSuggestionEngine menyarankan interval & spesifikasi relevan secara lokal',
      () {
        expect(IntervalSuggestionEngine.suggest('a'), isEmpty);

        final roSuggestions = IntervalSuggestionEngine.suggest('Filter Air RO');
        expect(roSuggestions, isNotEmpty);
        expect(roSuggestions.first.id, 'sug_ro_filter');
        expect(roSuggestions.first.triggerType, TriggerType.usage);
        expect(roSuggestions.first.intervalValue, 1000);
        expect(roSuggestions.first.unitCode, 'liter');

        final pumpSuggestions = IntervalSuggestionEngine.suggest('Pompa air');
        expect(pumpSuggestions.length, 1);
        expect(pumpSuggestions.first.id, 'sug_water_pump');
        expect(pumpSuggestions.first.intervalValue, 180);

        expect(
          IntervalSuggestionEngine.suggest('Kaca Jendela').map((e) => e.id),
          isNot(contains('sug_ac')),
        );

        final carOil = IntervalSuggestionEngine.suggest('Oli Mobil Avanza');
        expect(carOil.first.id, 'sug_car_oil');
        expect(carOil.first.intervalValue, 5000);
      },
    );

    test(
      'WidgetSnapshotBuilder membangun snapshot 2x2 & 4x2 urut urgensi dengan JSON valid',
      () {
        final now = DateTime(2026, 11, 25);
        final snapshot = WidgetSnapshotBuilder.build(
          items: <MaintenanceItem>[
            MaintenanceItem(
              id: 'safe_1',
              name: 'Cuci Gudang',
              category: MaintenanceCategory.homeElectronics,
              scope: MaintenanceScope.personal,
              triggerType: TriggerType.time,
              intervalValue: 90,
              unitLabel: 'hari',
              lastCompletedAt: DateTime(2026, 11, 24),
            ),
            MaintenanceItem(
              id: 'due_1',
              name: 'Ganti Air Akuarium',
              category: MaintenanceCategory.hobby,
              scope: MaintenanceScope.personal,
              triggerType: TriggerType.time,
              intervalValue: 7,
              unitLabel: 'hari',
              lastCompletedAt: DateTime(2026, 11, 15), // overdue
            ),
            MaintenanceItem(
              id: 'soon_1',
              name: 'Cek Ban Mobil',
              category: MaintenanceCategory.vehicle,
              scope: MaintenanceScope.personal,
              triggerType: TriggerType.time,
              intervalValue: 14,
              unitLabel: 'hari',
              lastCompletedAt: DateTime(2026, 11, 12), // 1 hari lagi
            ),
          ],
          now: now,
          languageCode: 'id',
        );

        expect(snapshot.dueTodayCount, 2);
        expect(snapshot.tasks.length, 3);
        expect(snapshot.tasks.first.id, 'due_1');
        expect(snapshot.tasks.first.isCritical, isTrue);

        final parsed = jsonDecode(snapshot.toJsonString()) as Map<String, dynamic>;
        expect(parsed['dueTodayCount'], 2);
        expect((parsed['tasks'] as List<dynamic>).length, 3);
      },
    );

    test(
      'ReceiptParser mengekstrak nominal total, tanggal, nama toko, dan catatan serta mengabaikan nomor HP',
      () {
        const sampleReceipt = '''
BENGKEL MAJU JAYA
Telp: 081234567890
Tanggal: 25 Nov 2026
Oli Mesin SAE 10W-40   Rp 185.000
Jasa Ganti Oli         Rp 50.000
GRAND TOTAL            Rp 235.000,00
Kembali                Rp 15.000
Terima kasih
''';

        final parsed = ReceiptParser.parse(sampleReceipt);
        expect(parsed.merchantName, 'BENGKEL MAJU JAYA');
        expect(parsed.totalAmount, 235000);
        expect(parsed.receiptDate, DateTime(2026, 11, 25));
        expect(parsed.summaryNote, contains('Oli Mesin'));
        expect(parsed.summaryNote, isNot(contains('Terima kasih')));

        const fallbackReceipt = '''
TOKO SPAREPART SEJAHTERA
14/02/2027
Cartridge Filter RO 10 inch Rp 120.000
''';
        final fallback = ReceiptParser.parse(fallbackReceipt);
        expect(fallback.totalAmount, 120000);
        expect(fallback.receiptDate, DateTime(2027, 2, 14));
      },
    );

    test(
      'AssetActionsNotifier membersihkan foto yatim yang tidak lagi dirujuk aset lain saat ganti foto atau hapus aset',
      () async {
        final spyMedia = _SpyMediaService();
        final repo = InMemoryAssetRepository(<AssetIdentity>[
          const AssetIdentity(
            id: 'asset_shared_1',
            name: 'AC 1',
            category: MaintenanceCategory.homeElectronics,
            photoPath: 'rawat_photos/shared.jpg',
            receiptPhotoPath: 'rawat_photos/receipt_old.jpg',
          ),
          const AssetIdentity(
            id: 'asset_shared_2',
            name: 'AC 2',
            category: MaintenanceCategory.homeElectronics,
            photoPath: 'rawat_photos/shared.jpg',
          ),
        ]);
        final container = ProviderContainer(
          overrides: [
            assetRepositoryProvider.overrideWithValue(repo),
            mediaServiceProvider.overrideWithValue(spyMedia),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(assetActionsProvider.notifier);

        // Mengganti receiptPhotoPath AC 1 menghapus foto struk lama, namun mempertahankan shared.jpg.
        await notifier.saveAsset(
          const AssetIdentity(
            id: 'asset_shared_1',
            name: 'AC 1',
            category: MaintenanceCategory.homeElectronics,
            photoPath: 'rawat_photos/shared.jpg',
            receiptPhotoPath: 'rawat_photos/receipt_new.jpg',
          ),
        );
        expect(
          spyMedia.deletedCandidates,
          <String>['rawat_photos/receipt_old.jpg'],
        );

        // Menghapus AC 1 tidak menghapus shared.jpg karena masih dipakai AC 2.
        await notifier.deleteAsset('asset_shared_1');
        expect(
          spyMedia.actuallyDeleted,
          isNot(contains('rawat_photos/shared.jpg')),
        );
        expect(
          spyMedia.actuallyDeleted,
          containsAll(<String>[
            'rawat_photos/receipt_old.jpg',
            'rawat_photos/receipt_new.jpg',
          ]),
        );
      },
    );
  });
}

class _SpyScheduler extends InMemoryReminderScheduler {
  _SpyScheduler(this.scheduled);

  final List<MaintenanceItem> scheduled;

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {
    scheduled.add(item);
  }
}

class _SpyWarrantyScheduler extends InMemoryReminderScheduler {
  final List<String> scheduledWarrantyAssetIds = <String>[];
  final List<String> cancelledWarrantyAssetIds = <String>[];

  @override
  Future<void> scheduleWarrantyForAsset(AssetIdentity asset) async {
    scheduledWarrantyAssetIds.add(asset.id);
  }

  @override
  Future<void> cancelWarrantyForAsset(String assetId) async {
    cancelledWarrantyAssetIds.add(assetId);
  }
}

class _SpyMediaService extends NoopMediaService {
  final List<String> deletedCandidates = <String>[];
  final List<String> actuallyDeleted = <String>[];

  @override
  Future<void> deletePhotoIfUnused(
    String? storedPath, {
    Set<String> stillReferencedPaths = const <String>{},
  }) async {
    if (storedPath == null) return;
    deletedCandidates.add(storedPath);
    if (!stillReferencedPaths.contains(storedPath)) {
      actuallyDeleted.add(storedPath);
    }
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/services/file_transfer_service.dart';
import 'package:rawat/core/services/support_service.dart';
import 'package:rawat/core/services/widget_sync_service.dart';
import 'package:rawat/core/widgets/rawat_logo_mark.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/settings/domain/services/backup_zip_codec.dart';
import 'package:rawat/main.dart';

DateTime _testClock() => DateTime(2026, 11, 25);

/// Header & filter dashboard ikut tergulung; gulir kembali ke atas sebelum memakainya.
Future<void> _scrollDashboardToTop(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 3000));
  await tester.pumpAndSettle();
}

Widget _buildTestApp({
  InMemoryMaintenanceRepository? repo,
  InMemoryAssetRepository? assetRepo,
  InMemorySettingsRepository? settingsRepo,
  Locale? initialLocale,
}) {
  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        repo ?? InMemoryMaintenanceRepository(),
      ),
      assetRepositoryProvider.overrideWithValue(
        assetRepo ?? InMemoryAssetRepository(),
      ),
      shoppingRepositoryProvider.overrideWithValue(
        InMemoryShoppingRepository(),
      ),
      backupRepositoryProvider.overrideWithValue(
        InMemoryBackupRepository(),
      ),
      settingsRepositoryProvider.overrideWithValue(
        settingsRepo ?? InMemorySettingsRepository(),
      ),
      initialAppLocaleProvider.overrideWithValue(initialLocale),
      reminderSchedulerProvider.overrideWithValue(
        const InMemoryReminderScheduler(),
      ),
      clockProvider.overrideWithValue(_testClock),
    ],
    child: const RawatRutinApp(),
  );
}

void main() {
  testWidgets(
    'Beranda menampilkan daftar urut urgensi, 1-Tap Selesai Hari Ini + Undo, dan pindah tab',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final repo = InMemoryMaintenanceRepository();
      await tester.pumpWidget(_buildTestApp(repo: repo));
      await tester.pumpAndSettle();

      // Pastikan logo identitas resmi, judul aplikasi, dan item Pribadi muncul
      expect(find.byType(RawatLogoMark), findsOneWidget);
      expect(find.text('RawatRutin'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Ganti Oli Motor Harian'), findsOneWidget);
      expect(find.text('Cuci AC Ruang Tamu'), findsOneWidget);

      // Klik 1-Tap Reset pada kartu paling atas (Ganti Oli Motor Harian)
      await tester.tap(find.text('Selesai Hari Ini').first);
      await tester.pumpAndSettle();

      // Toast konfirmasi beserta tombol Urungkan & + Catatan muncul
      expect(find.text('Urungkan'), findsOneWidget);
      expect(find.text('+ Catatan'), findsOneWidget);

      // Klik Urungkan -> kembali ke kondisi semula
      await tester.tap(find.text('Urungkan'));
      await tester.pumpAndSettle();
      expect(find.text('Urungkan'), findsNothing);

      // Beralih ke mode Rumah
      await tester.tap(find.text('Rumah'));
      await tester.pumpAndSettle();
      expect(find.text('Ganti Filter Air RO Dapur'), findsOneWidget);
      expect(find.text('Isi Token Listrik Utama'), findsOneWidget);

      // Navigasi ke tab Belanja & Backup
      await tester.tap(find.text('Belanja'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Belanja Sparepart'), findsOneWidget);

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan & Backup'), findsOneWidget);
    },
  );

  testWidgets(
    'Audit Responsif UI: seluruh layar bebas RenderFlex overflow pada 320x568 + font 1.5x',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        tester.platformDispatcher.clearLocalesTestValue();
      });

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Aktifkan _CompletionFeedbackCard di 320dp + 1.5x font untuk memastikan bebas overflow
      final completeBtn = find.text('Selesai Hari Ini').first;
      await tester.ensureVisible(completeBtn);
      await tester.pumpAndSettle();
      await tester.tap(completeBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Cek mode Rumah (4 metadata badge + tombol meter)
      await _scrollDashboardToTop(tester);
      final rumahBtn = find.text('Rumah');
      await tester.ensureVisible(rumahBtn);
      await tester.pumpAndSettle();
      await tester.tap(rumahBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Buka layar Detail Barang di 320dp + 1.5x font
      final filterRo = find.text('Ganti Filter Air RO Dapur');
      await tester.ensureVisible(filterRo);
      await tester.pumpAndSettle();
      await tester.tap(filterRo);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Kembali lalu buka layar Tambah Barang (uji Segmented/ChoiceChip & field meter)
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final usageBtn = find.text('Angka (Km/L)');
      await tester.scrollUntilVisible(
        usageBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(usageBtn);
      await tester.pumpAndSettle();
      final householdBtn = find.text('Berbagi Rumah');
      await tester.scrollUntilVisible(
        householdBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(householdBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Kembali lalu uji tab Belanja & Backup di 320dp + 1.5x font
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Belanja'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Uji Pengaturan & Uji Notifikasi di 320dp + 1.5x font
      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      final testNotifBtn = find.text('Kirim Notifikasi Uji');
      await tester.scrollUntilVisible(
        testNotifBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(testNotifBtn);
      await tester.pumpAndSettle();
      expect(
        find.text('Notifikasi uji dikirim! Periksa bilah status perangkat.'),
        findsOneWidget,
      );
      final simBtn = find.text('Simulasi Alarm Item Nyata (5 Detik)');
      await tester.scrollUntilVisible(
        simBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(simBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Audit Responsif UI: bebas RenderFlex overflow pada Landscape (640x320) & Tablet (1024x768)',
    (WidgetTester tester) async {
      // 1. Landscape HP sempit (tinggi hanya 320dp)
      tester.view.physicalSize = const Size(640, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // 2. Layar Tablet 1024x768
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Card).first).width, lessThanOrEqualTo(760));

      // Buka Tambah Barang di Tablet -> form & CTA dibatasi maxWidth 760
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(TextFormField).first).width,
        lessThanOrEqualTo(760),
      );
      expect(
        tester.getSize(find.byType(FilledButton).first).width,
        lessThanOrEqualTo(760),
      );

      // Kembali lalu buka Detail Barang di Tablet -> kartu, SliverList & CTA dibatasi maxWidth 760
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuci AC Ruang Tamu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SliverList), findsOneWidget);
      expect(
        tester.getSize(find.byType(Card).first).width,
        lessThanOrEqualTo(760),
      );
      expect(
        tester.getSize(find.byType(FilledButton).first).width,
        lessThanOrEqualTo(760),
      );
    },
  );

  testWidgets(
    'Multi-bahasa (l10n): ganti bahasa langsung dari Indonesia ke Inggris tanpa overflow di 320dp',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        tester.platformDispatcher.clearLocalesTestValue();
      });

      final settingsRepo = InMemorySettingsRepository();
      await tester.pumpWidget(_buildTestApp(settingsRepo: settingsRepo));
      await tester.pumpAndSettle();
      expect(find.text('Selesai Hari Ini'), findsWidgets);

      // Buka tab Pengaturan & ubah bahasa ke Inggris
      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inggris'));
      await tester.pumpAndSettle();

      // Label navigasi & layar Pengaturan langsung berubah ke Bahasa Inggris
      expect(find.text('Settings & Backup'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Shopping'), findsOneWidget);
      expect(await settingsRepo.getSavedLocaleCode(), 'en');
      expect(tester.takeException(), isNull);

      // Kembali ke Home dalam Bahasa Inggris di 320dp + 1.5x font
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Done Today'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Simulasikan restart aplikasi dengan membaca kembali kode bahasa tersimpan
      final savedCode = await settingsRepo.getSavedLocaleCode();
      expect(savedCode, 'en');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _buildTestApp(
          settingsRepo: settingsRepo,
          initialLocale: Locale(savedCode!),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Done Today'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Edit mempertahankan snooze & menutup sheet catatan membatalkan pencatatan servis (RISK-4.1, RISK-4.2)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final repo = InMemoryMaintenanceRepository();
      await tester.pumpWidget(_buildTestApp(repo: repo));
      await tester.pumpAndSettle();

      // Buka Detail Cuci AC Ruang Tamu
      await tester.tap(find.text('Cuci AC Ruang Tamu'));
      await tester.pumpAndSettle();

      // 1. Tap Catat Perawatan lalu tutup sheet catatan (klik luar) -> tidak boleh reset 100%
      await tester.tap(find.text('Catat Perawatan & Reset 100%'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Catatan'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      final afterDismiss =
          await repo.getItemById('seed_cuci_ac') as Success<MaintenanceItem>;
      expect(
        afterDismiss.data.lastCompletedAt,
        DateTime(2026, 9, 24),
      );

      // 2. Snooze 1 hari lalu Edit -> snoozedUntil wajib tetap tersimpan
      await tester.tap(find.text('Tunda 1 Hari'));
      await tester.pumpAndSettle();
      final snoozed =
          (await repo.getItemById('seed_cuci_ac') as Success<MaintenanceItem>)
              .data;
      expect(snoozed.snoozedUntil, isNotNull);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      final afterEdit =
          (await repo.getItemById('seed_cuci_ac') as Success<MaintenanceItem>)
              .data;
      expect(afterEdit.snoozedUntil, equals(snoozed.snoozedUntil));
    },
  );

  testWidgets(
    'Feedback bar selesai menutup otomatis setelah 6 detik & landscape memakai CustomScrollView (UI-P3)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      tester.view.physicalSize = const Size(640, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearLocalesTestValue();
      });

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Pada layar pendek landscape (< 480dp), header dan daftar digabung dalam CustomScrollView
      expect(find.byType(CustomScrollView), findsOneWidget);

      // Scroll ke tombol Selesai Hari Ini pada CustomScrollView (sekaligus menguji header ikut bergulir)
      final completeButton = find.text('Selesai Hari Ini').first;
      await tester.ensureVisible(completeButton);
      await tester.pumpAndSettle();

      // Tap Selesai Hari Ini -> feedback bar muncul, lalu menghilang otomatis pasca 6 detik
      await tester.tap(completeButton);
      await tester.pumpAndSettle();
      expect(find.text('Urungkan'), findsOneWidget);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('Urungkan'), findsNothing);

      // Pastikan tombol tutup pencarian inline tetap mudah diakses saat mode cari di landscape (UI-P3).
      await _scrollDashboardToTop(tester);
      await tester.tap(find.byKey(const ValueKey<String>('dashboard_search_toggle')));
      await tester.pumpAndSettle();
      final inlineClose = find.byKey(
        const ValueKey<String>('dashboard_search_close_inline'),
      );
      expect(inlineClose, findsOneWidget);
      await tester.tap(inlineClose);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('dashboard_search_field')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Filter status menyaring kartu sesuai tingkat urgensi dan bisa dihapus lagi (T5)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final repo = InMemoryMaintenanceRepository();
      final all =
          ((await repo.getAllItems()) as Success<List<MaintenanceItem>>).data
              .where((i) => i.scope == MaintenanceScope.personal)
              .toList();
      final now = _testClock();

      await tester.pumpWidget(_buildTestApp(repo: repo));
      await tester.pumpAndSettle();

      for (final level in HealthLevel.values) {
        await tester.tap(find.byKey(ValueKey<String>('status_filter_${level.name}')));
        await tester.pumpAndSettle();
        for (final item in all) {
          expect(
            find.text(item.name),
            item.healthLevel(now) == level ? findsOneWidget : findsNothing,
            reason: '${item.name} pada filter ${level.name}',
          );
        }
        // Tap ulang chip yang sama menghapus filter status.
        await tester.tap(find.byKey(ValueKey<String>('status_filter_${level.name}')));
        await tester.pumpAndSettle();
        for (final item in all) {
          expect(find.text(item.name), findsOneWidget);
        }
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pencarian nama barang menyaring kartu, kosong menampilkan Hapus Filter (T6)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        tester.platformDispatcher.clearLocalesTestValue();
      });

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      expect(find.text('Ganti Oli Motor Harian'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('dashboard_search_toggle')));
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey<String>('dashboard_search_field'));
      expect(field, findsOneWidget);
      // Mode cari menyembunyikan baris brand agar hasil tetap terlihat (F3).
      expect(find.text('RawatRutin'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);

      await tester.enterText(field, 'cuci ac');
      await tester.pumpAndSettle();
      expect(find.text('Cuci AC Ruang Tamu'), findsOneWidget);
      expect(find.text('Ganti Oli Motor Harian'), findsNothing);

      await tester.enterText(field, 'zzz-tidak-ada');
      await tester.pumpAndSettle();
      expect(find.text('Tidak Ada Barang yang Cocok'), findsOneWidget);
      expect(find.byIcon(Icons.filter_alt_off_rounded), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsNothing); // FAB disembunyikan saat mencari

      await tester.ensureVisible(find.text('Hapus Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Ganti Oli Motor Harian'), findsOneWidget);
      await _scrollDashboardToTop(tester);
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);

      // Menutup pencarian menyembunyikan kolom cari.
      await tester.tap(find.byKey(const ValueKey<String>('dashboard_search_toggle')));
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('RawatRutin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pilihan scope, kategori, dan status tetap tersimpan setelah aplikasi dibuka ulang (T7)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final settingsRepo = InMemorySettingsRepository();

      await tester.pumpWidget(_buildTestApp(settingsRepo: settingsRepo));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rumah'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('status_filter_safe')),
      );
      await tester.pumpAndSettle();

      expect(await settingsRepo.getValue('dashboard_scope'), 'household');
      expect(await settingsRepo.getValue('dashboard_status'), 'safe');

      // Simulasi buka ulang aplikasi: ProviderScope baru, penyimpanan sama.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_buildTestApp(settingsRepo: settingsRepo));
      await tester.pumpAndSettle();

      final safeChip = tester.widget<FilterChip>(
        find.byKey(const ValueKey<String>('status_filter_safe')),
      );
      expect(safeChip.selected, isTrue);
      expect(find.text('Ganti Oli Motor Harian'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Chip Kategori di awal baris membuka menu dan menyaring per kategori (F2)',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      final menuChip = find.byKey(
        const ValueKey<String>('category_filter_menu'),
      );
      expect(menuChip, findsOneWidget);
      expect(tester.getTopLeft(menuChip).dx, lessThan(40));
      expect(find.text('Kategori'), findsOneWidget);

      await tester.tap(menuChip);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('category_option_vehicle')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ganti Oli Motor Harian'), findsOneWidget);
      expect(find.text('Cuci AC Ruang Tamu'), findsNothing);
      expect(
        find.descendant(of: menuChip, matching: find.text('Kendaraan')),
        findsOneWidget,
      );

      await tester.tap(menuChip);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('category_option_all')),
        findsOneWidget,
      );

      // Tombol Back menutup menu kategori alih-alih keluar dari aplikasi (RISK-4.3).
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('category_option_all')),
        findsNothing,
      );
      expect(menuChip, findsOneWidget);

      await tester.tap(menuChip);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('category_option_all')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cuci AC Ruang Tamu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'deleteItem membatalkan alarm & menaikkan dataRevision hanya saat hapus DB sukses (RISK-6.1)',
    () async {
      final spyScheduler = _RecordingCancelScheduler();
      final failingRepo = _FailingDeleteRepo();

      final failContainer = ProviderContainer(
        overrides: [
          maintenanceRepositoryProvider.overrideWithValue(failingRepo),
          settingsRepositoryProvider.overrideWithValue(
            InMemorySettingsRepository(),
          ),
          reminderSchedulerProvider.overrideWithValue(spyScheduler),
          clockProvider.overrideWithValue(_testClock),
        ],
      );
      addTearDown(failContainer.dispose);
      await failContainer.read(dashboardNotifierProvider.future);
      final initialRevision = failContainer.read(dataRevisionProvider);

      final failErr = await failContainer
          .read(dashboardNotifierProvider.notifier)
          .deleteItem('seed_cuci_ac');
      expect(failErr, isNotNull);
      expect(spyScheduler.cancelledIds, isEmpty);
      expect(failContainer.read(dataRevisionProvider), initialRevision);

      final okContainer = ProviderContainer(
        overrides: [
          maintenanceRepositoryProvider.overrideWithValue(
            InMemoryMaintenanceRepository(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            InMemorySettingsRepository(),
          ),
          reminderSchedulerProvider.overrideWithValue(spyScheduler),
          clockProvider.overrideWithValue(_testClock),
        ],
      );
      addTearDown(okContainer.dispose);
      await okContainer.read(dashboardNotifierProvider.future);
      final okBefore = okContainer.read(dataRevisionProvider);

      final okErr = await okContainer
          .read(dashboardNotifierProvider.notifier)
          .deleteItem('seed_cuci_ac');
      expect(okErr, isNull);
      expect(spyScheduler.cancelledIds, <String>['seed_cuci_ac']);
      expect(okContainer.read(dataRevisionProvider), okBefore + 1);
    },
  );

  testWidgets(
    'Pengaturan menampilkan tombol Masukan & Saran dan dialog Kebijakan Privasi dengan link web',
    (WidgetTester tester) async {
      tester.platformDispatcher.localesTestValue = const <Locale>[
        Locale('id', 'ID'),
      ];
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        tester.platformDispatcher.clearLocalesTestValue();
      });

      final spySupport = _SpySupportService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(
              InMemoryMaintenanceRepository(),
            ),
            shoppingRepositoryProvider.overrideWithValue(
              InMemoryShoppingRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(
              InMemoryBackupRepository(),
            ),
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            initialAppLocaleProvider.overrideWithValue(const Locale('id')),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
            supportServiceProvider.overrideWithValue(spySupport),
            clockProvider.overrideWithValue(_testClock),
          ],
          child: const RawatRutinApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      final settingsScroll = find.byType(Scrollable).last;
      final feedbackBtn = find.byKey(
        const ValueKey<String>('settings_feedback_button'),
      );
      await tester.scrollUntilVisible(
        feedbackBtn,
        300,
        scrollable: settingsScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(feedbackBtn);
      await tester.pumpAndSettle();
      expect(spySupport.feedbackCalls.length, 1);
      expect(
        spySupport.feedbackCalls.single.address,
        'hwaheedxy354@gmail.com',
      );
      expect(spySupport.feedbackCalls.single.languageTag, 'id');

      final privacyBtn = find.byKey(
        const ValueKey<String>('settings_privacy_button'),
      );
      await tester.scrollUntilVisible(
        privacyBtn,
        300,
        scrollable: settingsScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(privacyBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('on-device'), findsOneWidget);
      expect(find.textContaining('H-30 garansi'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Firebase Crashlytics'),
        ),
        findsOneWidget,
      );
      expect(find.text('Baca Versi Lengkap (Web)'), findsOneWidget);

      await tester.tap(find.text('Baca Versi Lengkap (Web)'));
      await tester.pumpAndSettle();
      expect(
        spySupport.openedUrls,
        <String>['https://scovandis.github.io/Rawat-Rutin-Privacy-policy/?lang=id'],
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'DashboardNotifier mengunci aksi snooze/delete ganda dan AppLocaleNotifier menserikan sync bahasa (RISK-3.1)',
    () async {
      final gate = Completer<void>();
      final repo = _DelayedConcurrencyRepo(gate.future);
      final scheduler = _RecordingLocaleScheduler();
      final container = ProviderContainer(
        overrides: [
          maintenanceRepositoryProvider.overrideWithValue(repo),
          assetRepositoryProvider.overrideWithValue(
            InMemoryAssetRepository(<AssetIdentity>[
              AssetIdentity(
                id: 'warranty_asset_1',
                name: 'AC Daikin',
                category: MaintenanceCategory.homeElectronics,
                warrantyExpiresAt: DateTime(2027, 8, 1),
              ),
            ]),
          ),
          settingsRepositoryProvider.overrideWithValue(
            InMemorySettingsRepository(),
          ),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          clockProvider.overrideWithValue(_testClock),
        ],
      );
      addTearDown(container.dispose);

      final dashState = await container.read(dashboardNotifierProvider.future);
      final targetItem = dashState.visibleItems.first;
      final notifier = container.read(dashboardNotifierProvider.notifier);

      final firstSnooze = notifier.snoozeItem(item: targetItem, days: 3);
      final secondSnooze = notifier.snoozeItem(item: targetItem, days: 5);
      final overlappingDelete = notifier.deleteItem(targetItem.id);

      expect(
        container.read(dashboardNotifierProvider).value?.busyItemIds,
        contains(targetItem.id),
      );
      gate.complete();
      await Future.wait<Object?>([firstSnooze, secondSnooze, overlappingDelete]);

      expect(repo.snoozeCallCount, 1);
      expect(repo.deleteCallCount, 0);
      expect(
        container.read(dashboardNotifierProvider).value?.busyItemIds,
        isEmpty,
      );

      final localeNotifier = container.read(appLocaleProvider.notifier);
      final f1 = localeNotifier.setLocale(const Locale('en'));
      final f2 = localeNotifier.setLocale(const Locale('id'));
      await Future.wait<void>([f1, f2]);

      expect(scheduler.reconciledLangs, <String?>['en', 'id']);
      expect(
        scheduler.reconciledAssetBatches,
        <List<String>>[
          <String>['warranty_asset_1'],
          <String>['warranty_asset_1'],
        ],
      );
    },
  );

  testWidgets(
    'Tambah dari Template Paket menampilkan kategori, checklist tugas, dan menyimpan batch tanpa overflow di 320dp',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final repo = InMemoryMaintenanceRepository(initialItems: const []);
      final assetRepo = InMemoryAssetRepository();
      await tester.pumpWidget(
        _buildTestApp(
          repo: repo,
          assetRepo: assetRepo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Tambah Barang'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('add_from_template_button')));
      await tester.pumpAndSettle();

      final catChip = find.byKey(const ValueKey<String>('tpl_cat_vehicle'));
      await tester.ensureVisible(catChip);
      await tester.tap(catChip);
      await tester.pumpAndSettle();
      final carCard = find.byKey(const ValueKey<String>('pack_card_pack_daily_car'));
      await tester.ensureVisible(carCard);
      await tester.tap(carCard);
      await tester.pumpAndSettle();

      expect(find.text('Simpan 5 Tugas & Aktifkan Alarm'), findsOneWidget);

      final batteryCheckbox = find.text('Cek Aki & Tegangan Pengisian');
      await tester.scrollUntilVisible(
        batteryCheckbox,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(batteryCheckbox);
      await tester.pumpAndSettle();

      expect(find.text('Simpan 4 Tugas & Aktifkan Alarm'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('template_save_batch_button')));
      await tester.pumpAndSettle();

      final savedItems =
          (await repo.getAllItems() as Success<List<MaintenanceItem>>).data;
      final savedAssets =
          (await assetRepo.getAllAssets() as Success<List<AssetIdentity>>).data;
      expect(savedItems.length, 4);
      expect(savedAssets.length, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pengaturan dapat mengekspor ke file JSON dan mengimpor file JSON dengan mode Gabung (Merge)',
    (WidgetTester tester) async {
      final spyTransfer = _SpyFileTransferService(
        pickedFile: (
          name: 'backup_test.json',
          bytes: Uint8List.fromList(
            utf8.encode('{"app":"RawatRutin","schema_version":3,"items":[]}'),
          ),
        ),
      );
      final spyBackupRepo = _SpyBackupRepo();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(
              InMemoryMaintenanceRepository(),
            ),
            assetRepositoryProvider.overrideWithValue(
              InMemoryAssetRepository(),
            ),
            shoppingRepositoryProvider.overrideWithValue(
              InMemoryShoppingRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(spyBackupRepo),
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            initialAppLocaleProvider.overrideWithValue(const Locale('id')),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
            fileTransferServiceProvider.overrideWithValue(spyTransfer),
            clockProvider.overrideWithValue(_testClock),
          ],
          child: const RawatRutinApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      final saveBtn = find.byKey(const ValueKey<String>('settings_save_json_button'));
      await tester.scrollUntilVisible(
        saveBtn,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(spyTransfer.savedFiles.single, startsWith('rawatrutin_backup_'));

      final restoreBtn = find.byKey(const ValueKey<String>('settings_restore_button'));
      await tester.scrollUntilVisible(
        restoreBtn,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gabung (Merge)'));
      await tester.pumpAndSettle();

      final pickFileBtn =
          find.byKey(const ValueKey<String>('restore_pick_file_button'));
      await tester.ensureVisible(pickFileBtn);
      await tester.tap(pickFileBtn);
      await tester.pumpAndSettle();

      final confirmBtn =
          find.byKey(const ValueKey<String>('restore_confirm_button'));
      await tester.ensureVisible(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(spyBackupRepo.lastMode, RestoreConflictMode.merge);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Kartu Identitas Aset menyimpan spec custom key-value dan Salin Spesifikasi bebas overflow di 320dp',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final assetRepo = InMemoryAssetRepository();
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<Object?, Object?>;
            copiedText = args['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      await tester.pumpWidget(
        _buildTestApp(
          assetRepo: assetRepo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('dashboard_assets_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('assets_add_fab')),
        findsNothing,
      );
      final addAssetBtn = find.text('Tambah Aset');
      await tester.ensureVisible(addAssetBtn);
      await tester.pumpAndSettle();
      await tester.tap(addAssetBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('asset_name_field')),
        'Ban Mobil Avanza',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('asset_brand_field')),
        'Bridgestone Ecopia',
      );

      final formScrollable = find.descendant(
        of: find.byType(CustomScrollView).last,
        matching: find.byType(Scrollable),
      ).first;

      final addSpecBtn = find.byKey(const ValueKey<String>('asset_add_spec_button'));
      await tester.drag(formScrollable, const Offset(0, -260));
      await tester.pumpAndSettle();
      await tester.ensureVisible(addSpecBtn);
      await tester.pumpAndSettle();
      await tester.tap(addSpecBtn);
      await tester.pumpAndSettle();

      final specKeyField = find.byKey(const ValueKey<String>('asset_spec_key_0'));
      await tester.drag(formScrollable, const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.ensureVisible(specKeyField);
      await tester.pumpAndSettle();
      await tester.enterText(specKeyField, 'Ukuran');
      await tester.enterText(
        find.byKey(const ValueKey<String>('asset_spec_val_0')),
        '195/65 R15',
      );

      await tester.tap(find.byKey(const ValueKey<String>('asset_save_button')));
      await tester.pumpAndSettle();

      final savedAssets =
          (await assetRepo.getAllAssets() as Success<List<AssetIdentity>>).data;
      expect(savedAssets.length, 1);

      await tester.tap(
        find.byKey(ValueKey<String>('asset_card_${savedAssets.single.id}')),
      );
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const ValueKey<String>('asset_copy_specs_button'));
      final detailScrollable = find.descendant(
        of: find.byType(CustomScrollView).last,
        matching: find.byType(Scrollable),
      ).first;
      await tester.scrollUntilVisible(
        copyBtn,
        200,
        scrollable: detailScrollable,
      );
      await tester.pumpAndSettle();
      await tester.tap(copyBtn);
      await tester.pumpAndSettle();

      expect(copiedText, contains('*Ban Mobil Avanza*'));
      expect(copiedText, contains('Bridgestone Ecopia'));
      expect(copiedText, contains('Ukuran: 195/65 R15'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Statistik menampilkan ringkasan biaya, kepatuhan, ranking, & forecast bebas overflow di 320dp + 1.5x',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final assetRepo = InMemoryAssetRepository(<AssetIdentity>[
        const AssetIdentity(
          id: 'asset_mobil_1',
          name: 'Mobil Harian',
          category: MaintenanceCategory.vehicle,
        ),
      ]);
      final maintRepo = InMemoryMaintenanceRepository(
        initialItems: <MaintenanceItem>[
          MaintenanceItem(
            id: 'item_oli_1',
            name: 'Ganti Oli Mesin',
            category: MaintenanceCategory.vehicle,
            scope: MaintenanceScope.personal,
            triggerType: TriggerType.time,
            intervalValue: 30,
            unitLabel: 'hari',
            lastCompletedAt: DateTime(2026, 10, 30),
            assetId: 'asset_mobil_1',
          ),
        ],
        initialLogs: <MaintenanceLog>[
          MaintenanceLog(
            id: 'log_stat_1',
            itemId: 'item_oli_1',
            completedAt: DateTime(2026, 11, 20),
            previousLastCompletedAt: DateTime(2026, 10, 20),
            costAmount: 350000,
            dueAtCompletion: DateTime(2026, 11, 21),
          ),
        ],
      );

      await tester.pumpWidget(
        _buildTestApp(
          repo: maintRepo,
          assetRepo: assetRepo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Statistik Perawatan'), findsWidgets);
      expect(find.textContaining('350.000'), findsWidgets);
      expect(find.textContaining('100%'), findsWidgets);
      expect(find.textContaining('Mobil Harian'), findsWidgets);
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AddItemScreen menampilkan saran interval otomatis saat mengetik nama barang tanpa overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(
        _buildTestApp(initialLocale: const Locale('id')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      final nameField = find.byKey(const ValueKey<String>('add_item_name_field'));
      await tester.ensureVisible(nameField);
      await tester.pumpAndSettle();
      await tester.enterText(nameField, 'Pompa Air Sanyo');
      await tester.pumpAndSettle();

      final chip = find.byKey(const ValueKey<String>('suggestion_sug_water_pump'));
      expect(chip, findsOneWidget);
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();

      expect(find.text('180'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pengaturan mendukung ekspor ZIP, PDF, CSV serta restore ZIP tanpa overflow di 320dp + 1.5x',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final backupRepo = _SpyBackupRepo();
      final exportedJson =
          (await backupRepo.exportBackupJson(_testClock())
                  as Success<(String, BackupSummary)>)
              .data
              .$1;
      final zipArchive = BackupZipCodec.encode(backupJson: exportedJson);
      final spyTransfer = _SpyFileTransferService(
        pickedFile: (
          name: 'rawatrutin_backup_20261125.zip',
          bytes: zipArchive,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(
              InMemoryMaintenanceRepository(),
            ),
            assetRepositoryProvider.overrideWithValue(InMemoryAssetRepository()),
            shoppingRepositoryProvider.overrideWithValue(
              InMemoryShoppingRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(backupRepo),
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            fileTransferServiceProvider.overrideWithValue(spyTransfer),
            initialAppLocaleProvider.overrideWithValue(const Locale('id')),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
            clockProvider.overrideWithValue(_testClock),
          ],
          child: const RawatRutinApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final listFinder = find.byType(Scrollable).first;
      const exportKeys = <String>[
        'settings_save_zip_button',
        'settings_export_pdf_button',
        'settings_export_csv_button',
      ];
      for (var i = 0; i < exportKeys.length; i++) {
        final btn = find.byKey(ValueKey<String>(exportKeys[i]));
        await tester.scrollUntilVisible(btn, 250, scrollable: listFinder);
        await tester.pumpAndSettle();
        await tester.ensureVisible(btn);
        await tester.pumpAndSettle();
        await tester.tap(btn);
        await tester.runAsync(() async {
          final deadline = DateTime.now().add(const Duration(seconds: 3));
          while (spyTransfer.savedFiles.length <= i &&
              DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
        });
        await tester.pumpAndSettle();
      }

      expect(
        spyTransfer.savedFiles.any((f) => f.endsWith('.zip')),
        isTrue,
      );
      expect(
        spyTransfer.savedFiles.any((f) => f.endsWith('.pdf')),
        isTrue,
      );
      expect(
        spyTransfer.savedFiles.any((f) => f.endsWith('.csv')),
        isTrue,
      );

      final restoreBtn = find.byKey(const ValueKey<String>('settings_restore_button'));
      await tester.scrollUntilVisible(restoreBtn, -250, scrollable: listFinder);
      await tester.pumpAndSettle();
      await tester.ensureVisible(restoreBtn);
      await tester.pumpAndSettle();
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();

      final pickBtn = find.byKey(
        const ValueKey<String>('restore_pick_file_button'),
      );
      await tester.ensureVisible(pickBtn);
      await tester.pumpAndSettle();
      await tester.tap(pickBtn);
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 3));
        while (DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          final tf = tester.widget<TextField>(find.byType(TextField).last);
          if (tf.controller?.text.contains('"RawatRutin"') ?? false) {
            break;
          }
        }
      });
      await tester.pumpAndSettle();
      final confirmBtn = find.byKey(
        const ValueKey<String>('restore_confirm_button'),
      );
      await tester.ensureVisible(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(backupRepo.lastMode, RestoreConflictMode.overwrite);
      expect(find.textContaining('memulihkan'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'RawatRutinApp mengonsumsi antrean checkoff widget 4x2 dan menyinkronkan snapshot ke WidgetSyncService',
    (tester) async {
      final repo = InMemoryMaintenanceRepository();
      final spyWidget = _SpyWidgetSyncService(
        pendingCompletions: <String>['seed_cuci_ac'],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(repo),
            assetRepositoryProvider.overrideWithValue(InMemoryAssetRepository()),
            shoppingRepositoryProvider.overrideWithValue(
              InMemoryShoppingRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(
              InMemoryBackupRepository(),
            ),
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            widgetSyncServiceProvider.overrideWithValue(spyWidget),
            initialAppLocaleProvider.overrideWithValue(const Locale('id')),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
            clockProvider.overrideWithValue(_testClock),
          ],
          child: const RawatRutinApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(spyWidget.consumedOnce, isTrue);
      expect(spyWidget.syncedSnapshots, isNotEmpty);

      final updatedAc =
          (await repo.getItemById('seed_cuci_ac') as Success<MaintenanceItem>)
              .data;
      expect(updatedAc.lastCompletedAt, _testClock());
    },
  );

  testWidgets(
    'Scan Struk mengekstrak nominal biaya & catatan di LogNoteSheet bebas overflow 320dp + 1.5x',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final repo = InMemoryMaintenanceRepository();
      await tester.pumpWidget(
        _buildTestApp(
          repo: repo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      final acCard = find.text('Cuci AC Ruang Tamu');
      await tester.scrollUntilVisible(
        acCard,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(acCard);
      await tester.pumpAndSettle();

      final logWithNoteBtn = find.byIcon(Icons.check_circle_outline_rounded);
      await tester.tap(logWithNoteBtn);
      await tester.pumpAndSettle();

      final scanBtn = find.byKey(
        const ValueKey<String>('log_scan_receipt_button'),
      );
      await tester.ensureVisible(scanBtn);
      await tester.pumpAndSettle();
      await tester.tap(scanBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('receipt_paste_field')),
        'BENGKEL DINGIN\nCuci AC Inverter\nTOTAL Rp 275.000',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('receipt_parse_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('275000'), findsOneWidget);

      final saveNoteBtn = find.text('Simpan Catatan');
      await tester.ensureVisible(saveNoteBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveNoteBtn);
      await tester.pumpAndSettle();

      final logs =
          (await repo.getLogsForItem('seed_cuci_ac')
                  as Success<List<MaintenanceLog>>)
              .data;
      expect(logs.first.costAmount, 275000);
      expect(logs.first.note, contains('BENGKEL DINGIN'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ShowcaseView panduan fitur baru tampil 4 langkah di 320dp + 1.5x, menyimpan status, dan bisa diputar ulang dari Pengaturan',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final settingsRepo = InMemorySettingsRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            maintenanceRepositoryProvider.overrideWithValue(
              InMemoryMaintenanceRepository(),
            ),
            assetRepositoryProvider.overrideWithValue(
              InMemoryAssetRepository(),
            ),
            shoppingRepositoryProvider.overrideWithValue(
              InMemoryShoppingRepository(),
            ),
            backupRepositoryProvider.overrideWithValue(
              InMemoryBackupRepository(),
            ),
            settingsRepositoryProvider.overrideWithValue(settingsRepo),
            initialAppLocaleProvider.overrideWithValue(const Locale('id')),
            reminderSchedulerProvider.overrideWithValue(
              const InMemoryReminderScheduler(),
            ),
            featureTourEnabledProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(_testClock),
          ],
          child: const RawatRutinApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kartu Identitas Aset & Garansi'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Cepat & Paket Template'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Statistik & Perkiraan Biaya'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Cadangan ZIP, PDF/CSV & Widget'), findsOneWidget);
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Cadangan ZIP, PDF/CSV & Widget'), findsNothing);
      expect(await settingsRepo.getValue('feature_tour_v1_1_seen'), 'true');

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      final replayBtn = find.byKey(
        const ValueKey<String>('settings_replay_tour_button'),
      );
      await tester.scrollUntilVisible(
        replayBtn,
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(replayBtn);
      await tester.pumpAndSettle();

      expect(find.text('Kartu Identitas Aset & Garansi'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      expect(find.text('Kartu Identitas Aset & Garansi'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pengaturan tema tampilan (Ikuti Sistem, Terang, Gelap) mengubah MaterialApp & persisten bebas overflow di 320dp + 1.5x',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final settingsRepo = InMemorySettingsRepository();
      await tester.pumpWidget(
        _buildTestApp(
          settingsRepo: settingsRepo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );

      final darkChip = find.byKey(const ValueKey<String>('theme_chip_dark'));
      await tester.ensureVisible(darkChip);
      await tester.pumpAndSettle();
      await tester.tap(darkChip);
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      expect(await settingsRepo.getValue(appThemeModeSettingKey), 'dark');

      final lightChip = find.byKey(const ValueKey<String>('theme_chip_light'));
      await tester.ensureVisible(lightChip);
      await tester.pumpAndSettle();
      await tester.tap(lightChip);
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
      expect(await settingsRepo.getValue(appThemeModeSettingKey), 'light');

      final systemChip = find.byKey(const ValueKey<String>('theme_chip_system'));
      await tester.ensureVisible(systemChip);
      await tester.pumpAndSettle();
      await tester.tap(systemChip);
      await tester.pumpAndSettle();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );
      expect(await settingsRepo.getValue(appThemeModeSettingKey), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pengaturan menyembunyikan tips baterai HP Samsung/Xiaomi khusus di Windows',
    (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(
        _buildTestApp(initialLocale: const Locale('id')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      final notifBtn = find.text('Kirim Notifikasi Uji');
      await tester.scrollUntilVisible(
        notifBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Samsung/Xiaomi'), findsNothing);

      final saveZipBtn = find.byKey(
        const ValueKey<String>('settings_save_zip_button'),
      );
      await tester.scrollUntilVisible(
        saveZipBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(saveZipBtn, findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('settings_crash_reporting_switch')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('settings_share_zip_button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('settings_share_json_button')),
        findsNothing,
      );

      // Pastikan tombol Ambil Foto (kamera) disembunyikan pada form aset di Windows.
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('dashboard_assets_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah Aset'));
      await tester.pumpAndSettle();
      expect(find.text('Ambil Foto'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Navigasi adaptif beralih antara NavigationBar (640px) dan NavigationRail (1280px)',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(640, 720);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildTestApp(initialLocale: const Locale('id')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      tester.view.physicalSize = const Size(1280, 720);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
        isTrue,
      );

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan & Backup'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pintasan keyboard Ctrl+F membuka pencarian Beranda dan Esc menutupnya',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _buildTestApp(initialLocale: const Locale('id')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('dashboard_search_toggle')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('dashboard_search_field')),
        findsOneWidget,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('dashboard_search_field')),
        findsNothing,
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('dashboard_search_field')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Pengaturan menampilkan switch Laporan Crash Otomatis di Android bebas overflow 320dp + 1.5x dan persisten',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final settingsRepo = InMemorySettingsRepository();
      await tester.pumpWidget(
        _buildTestApp(
          settingsRepo: settingsRepo,
          initialLocale: const Locale('id'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      final crashSwitch = find.byKey(
        const ValueKey<String>('settings_crash_reporting_switch'),
      );
      await tester.scrollUntilVisible(
        crashSwitch,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(crashSwitch, findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(crashSwitch).value,
        isTrue,
      );
      final crashTestBtn = find.byKey(
        const ValueKey<String>('settings_test_crash_button'),
      );
      await tester.scrollUntilVisible(
        crashTestBtn,
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(crashTestBtn, findsOneWidget);

      await tester.tap(crashSwitch);
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(crashSwitch).value,
        isFalse,
      );
      expect(crashTestBtn, findsNothing);
      expect(
        await settingsRepo.getValue(appCrashReportingSettingKey),
        'false',
      );
      expect(tester.takeException(), isNull);
    },
  );
}

class _SpyWidgetSyncService implements WidgetSyncService {
  _SpyWidgetSyncService({required List<String> pendingCompletions})
      : _pending = List<String>.of(pendingCompletions);

  final List<String> _pending;
  final List<HomeWidgetSnapshot> syncedSnapshots = <HomeWidgetSnapshot>[];
  bool consumedOnce = false;

  @override
  Future<List<String>> consumePendingCompletions() async {
    consumedOnce = true;
    final copy = List<String>.of(_pending);
    _pending.clear();
    return copy;
  }

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {
    syncedSnapshots.add(snapshot);
  }
}

class _DelayedConcurrencyRepo extends InMemoryMaintenanceRepository {
  _DelayedConcurrencyRepo(this._gate);

  final Future<void> _gate;
  int snoozeCallCount = 0;
  int deleteCallCount = 0;

  @override
  Future<Result<MaintenanceItem>> snoozeItem({
    required String itemId,
    required DateTime snoozedUntil,
  }) async {
    snoozeCallCount++;
    await _gate;
    return super.snoozeItem(itemId: itemId, snoozedUntil: snoozedUntil);
  }

  @override
  Future<Result<void>> deleteItem(String itemId) async {
    deleteCallCount++;
    return super.deleteItem(itemId);
  }
}

class _RecordingLocaleScheduler extends InMemoryReminderScheduler {
  String? _currentLang;
  final List<String?> reconciledLangs = <String?>[];
  final List<List<String>> reconciledAssetBatches = <List<String>>[];

  @override
  void setPreferredLanguageCode(String? languageCode) {
    _currentLang = languageCode;
    super.setPreferredLanguageCode(languageCode);
  }

  @override
  Future<void> reconcileAll(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  }) async {
    final langAtStart = _currentLang;
    final assetIds = assets.map((a) => a.id).toList(growable: false);
    await Future<void>.delayed(Duration.zero);
    reconciledLangs.add(langAtStart);
    reconciledAssetBatches.add(assetIds);
  }
}

class _RecordingCancelScheduler extends InMemoryReminderScheduler {
  final List<String> cancelledIds = <String>[];

  @override
  Future<void> cancelForItem(String itemId) async {
    cancelledIds.add(itemId);
  }
}

class _FailingDeleteRepo extends InMemoryMaintenanceRepository {
  @override
  Future<Result<void>> deleteItem(String itemId) async {
    return const Error(
      DatabaseFailure(
        'Gagal menghapus barang',
        code: FailureCode.databaseDeleteItem,
      ),
    );
  }
}

class _SpySupportService implements SupportService {
  final List<String> openedUrls = <String>[];
  final List<({String address, String languageTag, String subjectPrefix})>
      feedbackCalls =
      <({String address, String languageTag, String subjectPrefix})>[];

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }

  @override
  Future<bool> sendFeedbackEmail({
    required String address,
    required String subjectPrefix,
    required String prompt,
    required String deviceInfoHeader,
    required String languageTag,
  }) async {
    feedbackCalls.add((
      address: address,
      languageTag: languageTag,
      subjectPrefix: subjectPrefix,
    ));
    return true;
  }
}

class _SpyFileTransferService implements FileTransferService {
  _SpyFileTransferService({this.pickedFile});

  final PickedRawFile? pickedFile;
  final List<String> savedFiles = <String>[];
  final List<String> sharedFiles = <String>[];

  @override
  Future<PickedRawFile?> pickFile({
    required String label,
    required List<String> extensions,
  }) async =>
      pickedFile;

  @override
  Future<bool> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required List<String> extensions,
  }) async {
    savedFiles.add(fileName);
    return true;
  }

  @override
  Future<bool> shareFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? subject,
  }) async {
    sharedFiles.add(fileName);
    return true;
  }
}

class _SpyBackupRepo extends InMemoryBackupRepository {
  RestoreConflictMode? lastMode;

  @override
  Future<Result<BackupSummary>> importBackupJson(
    String jsonPayload, {
    RestoreConflictMode mode = RestoreConflictMode.overwrite,
  }) {
    lastMode = mode;
    return super.importBackupJson(jsonPayload, mode: mode);
  }
}

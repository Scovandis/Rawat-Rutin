import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/main.dart';

DateTime _testClock() => DateTime(2026, 11, 25);

Widget _buildTestApp() {
  return ProviderScope(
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
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Pastikan judul aplikasi dan item Pribadi muncul
      expect(find.text('RawatRutin'), findsOneWidget);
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

      await tester.tap(find.text('Backup'));
      await tester.pumpAndSettle();
      expect(find.text('Penyimpanan Lokal & Backup'), findsOneWidget);
    },
  );

  testWidgets(
    'Audit Responsif UI: bebas RenderFlex overflow pada layar sempit 320x568 + skala font 1.5x',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Cek juga mode Rumah (dengan 4 metadata badge + tombol meter)
      await tester.tap(find.text('Rumah'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Cek tab Belanja di 320dp + 1.5x font
      await tester.tap(find.text('Belanja'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}

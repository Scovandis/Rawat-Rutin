import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/shopping/domain/entities/shopping_entry.dart';

/// Kontrak repository & scheduler yang di-override pada main.dart (atau di @Preview / Test).
/// Menjaga Presentation 100% bebas dari impor Data Layer / dart:io / dart:ffi.
final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  throw UnimplementedError(
    'maintenanceRepositoryProvider wajib di-override pada ProviderScope.',
  );
});

final reminderSchedulerProvider = Provider<MaintenanceReminderScheduler>((ref) {
  throw UnimplementedError(
    'reminderSchedulerProvider wajib di-override pada ProviderScope.',
  );
});

final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  throw UnimplementedError(
    'shoppingRepositoryProvider wajib di-override pada ProviderScope.',
  );
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  throw UnimplementedError(
    'backupRepositoryProvider wajib di-override pada ProviderScope.',
  );
});

/// Provider waktu saat ini agar perhitungan Health Bar mudah diuji secara deterministik.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Penanda revisi data lintas-fitur di level core agar tab Belanja & Backup ikut reaktif
/// tanpa mengimpor file internal dari features/maintenance/presentation/.
class DataRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final dataRevisionProvider = NotifierProvider<DataRevisionNotifier, int>(
  DataRevisionNotifier.new,
);

/// Penanda khusus saat pemulihan backup JSON selesai agar Dashboard memuat ulang dari DB.
final backupRestoreRevisionProvider =
    NotifierProvider<DataRevisionNotifier, int>(DataRevisionNotifier.new);

/// Mengatur bahasa aplikasi (null = ikuti sistem perangkat, 'id', atau 'en').
class AppLocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void setLocale(Locale? locale) => state = locale;
}

final appLocaleProvider = NotifierProvider<AppLocaleNotifier, Locale?>(
  AppLocaleNotifier.new,
);

// UseCase Providers (Pure Domain Wiring)
final getSortedDashboardItemsProvider = Provider<GetSortedDashboardItems>((
  ref,
) {
  return GetSortedDashboardItems(ref.watch(maintenanceRepositoryProvider));
});

final completeMaintenanceTodayProvider = Provider<CompleteMaintenanceToday>((
  ref,
) {
  return CompleteMaintenanceToday(
    ref.watch(maintenanceRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  );
});

final updateUsageMeterProvider = Provider<UpdateUsageMeter>((ref) {
  return UpdateUsageMeter(ref.watch(maintenanceRepositoryProvider));
});

final saveMaintenanceItemProvider = Provider<SaveMaintenanceItem>((ref) {
  return SaveMaintenanceItem(
    ref.watch(maintenanceRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  );
});

final snoozeMaintenanceReminderProvider = Provider<SnoozeMaintenanceReminder>((
  ref,
) {
  return SnoozeMaintenanceReminder(
    ref.watch(maintenanceRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  );
});

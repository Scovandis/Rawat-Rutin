import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/services/crash_reporting_service.dart';
import 'package:rawat/core/services/file_transfer_service.dart';
import 'package:rawat/core/services/media_service.dart';
import 'package:rawat/core/services/receipt_ocr_service.dart';
import 'package:rawat/core/services/support_service.dart';
import 'package:rawat/core/services/widget_sync_service.dart';
import 'package:rawat/features/maintenance/data/datasources/template_pack_datasource.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/repositories/asset_repository.dart';
import 'package:rawat/features/maintenance/domain/repositories/maintenance_repository.dart';
import 'package:rawat/features/maintenance/domain/repositories/template_pack_repository.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';
import 'package:rawat/features/settings/domain/repositories/settings_repository.dart';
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

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return InMemorySettingsRepository();
});

final assetRepositoryProvider = Provider<AssetRepository>((ref) {
  return InMemoryAssetRepository();
});

final templatePackRepositoryProvider = Provider<TemplatePackRepository>((ref) {
  return const AssetTemplatePackRepository();
});

final supportServiceProvider = Provider<SupportService>((ref) {
  return const NoopSupportService();
});

final fileTransferServiceProvider = Provider<FileTransferService>((ref) {
  return const NoopFileTransferService();
});

final mediaServiceProvider = Provider<MediaService>((ref) {
  return const NoopMediaService();
});

final widgetSyncServiceProvider = Provider<WidgetSyncService>((ref) {
  return const NoopWidgetSyncService();
});

final receiptOcrServiceProvider = Provider<ReceiptOcrService>((ref) {
  return const NoopReceiptOcrService();
});

final crashReportingServiceProvider = Provider<CrashReportingService>((ref) {
  return const NoopCrashReportingService();
});

final initialAppLocaleProvider = Provider<Locale?>((ref) => null);

const String appThemeModeSettingKey = 'app_theme_mode';

ThemeMode parseThemeMode(String? raw) {
  return switch (raw?.trim().toLowerCase()) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

String? serializeThemeMode(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => null,
  };
}

final initialAppThemeModeProvider = Provider<ThemeMode>(
  (ref) => ThemeMode.system,
);

const String appCrashReportingSettingKey = 'app_crash_reporting_enabled';

/// Default aktif agar error fatal di produksi tertangkap otomatis,
/// dan pengguna dapat mematikannya kapan saja lewat Pengaturan.
bool parseCrashReportingEnabled(String? raw) {
  if (raw == null) {
    return true;
  }
  return switch (raw.trim().toLowerCase()) {
    'false' || '0' || 'off' || 'no' => false,
    _ => true,
  };
}

String serializeCrashReportingEnabled(bool enabled) =>
    enabled ? 'true' : 'false';

final initialCrashReportingEnabledProvider = Provider<bool>((ref) => true);

final featureTourEnabledProvider = Provider<bool>((ref) => false);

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

/// Mengatur bahasa aplikasi (null = ikuti sistem perangkat, 'id', atau 'en')
/// serta menyimpannya secara persisten ke database lokal.
class AppLocaleNotifier extends Notifier<Locale?> {
  Future<void> _localeSyncQueue = Future<void>.value();

  @override
  Locale? build() => ref.watch(initialAppLocaleProvider);

  Future<void> setLocale(Locale? locale) {
    state = locale;
    final langCode = locale?.languageCode;
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    final maintRepo = ref.read(maintenanceRepositoryProvider);
    final assetRepo = ref.read(assetRepositoryProvider);

    final next = _localeSyncQueue.catchError((Object _) {}).then((_) async {
      await settingsRepo.saveLocaleCode(langCode);
      scheduler.setPreferredLanguageCode(langCode);
      final (itemsRes, assetsRes) = await (
        maintRepo.getAllItems(),
        assetRepo.getAllAssets(),
      ).wait;
      if (itemsRes case Success<List<MaintenanceItem>>(:final data)) {
        final assets = switch (assetsRes) {
          Success<List<AssetIdentity>>(data: final list) => list,
          _ => const <AssetIdentity>[],
        };
        await scheduler.reconcileAll(data, assets: assets);
      }
    });
    _localeSyncQueue = next;
    return next;
  }
}

final appLocaleProvider = NotifierProvider<AppLocaleNotifier, Locale?>(
  AppLocaleNotifier.new,
);

/// Mengatur tema tampilan aplikasi (Ikuti Sistem, Terang, atau Gelap)
/// serta menyimpannya secara persisten ke database lokal.
class AppThemeModeNotifier extends Notifier<ThemeMode> {
  Future<void> _themeSyncQueue = Future<void>.value();

  @override
  ThemeMode build() => ref.watch(initialAppThemeModeProvider);

  Future<void> setThemeMode(ThemeMode mode) {
    state = mode;
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final serialized = serializeThemeMode(mode);
    final next = _themeSyncQueue
        .catchError((Object _) {})
        .then((_) => settingsRepo.saveValue(appThemeModeSettingKey, serialized));
    _themeSyncQueue = next;
    return next;
  }
}

final appThemeModeProvider = NotifierProvider<AppThemeModeNotifier, ThemeMode>(
  AppThemeModeNotifier.new,
);

/// Mengatur izin pengumpulan laporan crash teknis secara persisten dan langsung
/// menyinkronkan statusnya ke CrashReportingService.
class AppCrashReportingNotifier extends Notifier<bool> {
  Future<void> _syncQueue = Future<void>.value();

  @override
  bool build() => ref.watch(initialCrashReportingEnabledProvider);

  Future<void> setEnabled(bool enabled) {
    state = enabled;
    final settingsRepo = ref.read(settingsRepositoryProvider);
    final crashService = ref.read(crashReportingServiceProvider);
    final serialized = serializeCrashReportingEnabled(enabled);
    final next = _syncQueue.catchError((Object _) {}).then((_) async {
      await settingsRepo.saveValue(appCrashReportingSettingKey, serialized);
      await crashService.setEnabled(enabled);
    });
    _syncQueue = next;
    return next;
  }
}

final appCrashReportingProvider =
    NotifierProvider<AppCrashReportingNotifier, bool>(
      AppCrashReportingNotifier.new,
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

final undoMaintenanceCompletionProvider = Provider<UndoMaintenanceCompletion>((
  ref,
) {
  return UndoMaintenanceCompletion(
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

final saveMaintenanceBatchProvider = Provider<SaveMaintenanceBatch>((ref) {
  return SaveMaintenanceBatch(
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

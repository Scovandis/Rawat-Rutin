import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/app_env.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/router/app_router.dart';
import 'package:rawat/core/services/crash_reporting_service.dart';
import 'package:rawat/core/services/file_transfer_service.dart';
import 'package:rawat/core/services/media_service.dart';
import 'package:rawat/core/services/notification_service.dart';
import 'package:rawat/core/services/receipt_ocr_service.dart';
import 'package:rawat/core/services/support_service.dart';
import 'package:rawat/core/services/widget_sync_service.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/data/datasources/asset_local_datasource.dart';
import 'package:rawat/features/maintenance/data/datasources/maintenance_local_datasource.dart';
import 'package:rawat/features/maintenance/data/repositories/asset_repository_impl.dart';
import 'package:rawat/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/settings/data/repositories/backup_repository_impl.dart';
import 'package:rawat/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:rawat/features/shopping/data/repositories/shopping_repository_impl.dart';
import 'package:rawat/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final localDataSource = MaintenanceLocalDataSource(database);
  final assetDataSource = AssetLocalDataSource(database);
  final maintenanceRepository = MaintenanceRepositoryImpl(localDataSource);
  final assetRepository = AssetRepositoryImpl(assetDataSource);
  final shoppingRepository = ShoppingRepositoryImpl(database);
  final settingsRepository = SettingsRepositoryImpl(database);
  final notificationService = LocalNotificationServiceImpl();
  final crashReportingService = FirebaseCrashReportingService();
  final backupRepository = BackupRepositoryImpl(database, notificationService);

  final savedCrashRaw = await settingsRepository.getValue(
    appCrashReportingSettingKey,
  );
  final initialCrashEnabled = parseCrashReportingEnabled(savedCrashRaw);
  await crashReportingService.initialize(
    enabled: initialCrashEnabled,
    flavorName: AppEnv.flavor.name,
    isProd: AppEnv.isProd,
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    unawaited(
      crashReportingService.recordFlutterError(details, fatal: true),
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Unhandled platform error: $error\n$stack');
    unawaited(
      crashReportingService.recordError(error, stack, fatal: true),
    );
    return true;
  };

  final savedLocaleCode = await settingsRepository.getSavedLocaleCode();
  final initialLocale = switch (savedLocaleCode) {
    'id' || 'en' => Locale(savedLocaleCode!),
    _ => null,
  };
  final savedThemeRaw = await settingsRepository.getValue(appThemeModeSettingKey);
  final initialThemeMode = parseThemeMode(savedThemeRaw);
  notificationService.setPreferredLanguageCode(initialLocale?.languageCode);

  // Rekonsiliasi pengingat aktif secara non-blocking setelah frame pertama
  // agar tahan terhadap OEM task killer (OneUI / HyperOS) maupun reboot.
  unawaited(
    maintenanceRepository.getAllItems().then((result) async {
      if (result case Success<List<MaintenanceItem>>(:final data)) {
        final assetRes = await assetRepository.getAllAssets();
        final assets = switch (assetRes) {
          Success<List<AssetIdentity>>(data: final assetList) => assetList,
          _ => const <AssetIdentity>[],
        };
        await notificationService.reconcileAll(data, assets: assets);
      }
    }),
  );

  runApp(
    ProviderScope(
      overrides: [
        maintenanceRepositoryProvider.overrideWithValue(maintenanceRepository),
        assetRepositoryProvider.overrideWithValue(assetRepository),
        shoppingRepositoryProvider.overrideWithValue(shoppingRepository),
        backupRepositoryProvider.overrideWithValue(backupRepository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        initialAppLocaleProvider.overrideWithValue(initialLocale),
        initialAppThemeModeProvider.overrideWithValue(initialThemeMode),
        initialCrashReportingEnabledProvider.overrideWithValue(
          initialCrashEnabled,
        ),
        crashReportingServiceProvider.overrideWithValue(crashReportingService),
        reminderSchedulerProvider.overrideWithValue(notificationService),
        supportServiceProvider.overrideWithValue(
          const MethodChannelSupportService(),
        ),
        fileTransferServiceProvider.overrideWithValue(
          const PlatformFileTransferService(),
        ),
        mediaServiceProvider.overrideWithValue(PlatformMediaService()),
        widgetSyncServiceProvider.overrideWithValue(
          const MethodChannelWidgetSyncService(),
        ),
        receiptOcrServiceProvider.overrideWithValue(
          const MlKitReceiptOcrService(),
        ),
        featureTourEnabledProvider.overrideWithValue(true),
      ],
      child: const RawatRutinApp(),
    ),
  );
}

class RawatRutinApp extends ConsumerStatefulWidget {
  const RawatRutinApp({super.key});

  @override
  ConsumerState<RawatRutinApp> createState() => _RawatRutinAppState();
}

class _RawatRutinAppState extends ConsumerState<RawatRutinApp>
    with WidgetsBindingObserver {
  static const MethodChannel _windowThemeChannel = MethodChannel(
    'com.rawat.rawat/window_theme',
  );

  bool _drainingWidgetQueue = false;
  bool? _lastTitleBarDark;

  void _syncWindowsTitleBar(ThemeMode mode, Brightness platformBrightness) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.windows) {
      return;
    }
    final isDark =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system && platformBrightness == Brightness.dark);
    if (_lastTitleBarDark == isDark) {
      return;
    }
    _lastTitleBarDark = isDark;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(
        _windowThemeChannel
            .invokeMethod<void>('setDarkTitleBar', isDark)
            .catchError((Object _) {}),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_drainWidgetPendingCompletions());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_drainWidgetPendingCompletions());
    }
  }

  Future<void> _drainWidgetPendingCompletions() async {
    if (_drainingWidgetQueue) {
      return;
    }
    _drainingWidgetQueue = true;
    try {
      final pendingIds = await ref
          .read(widgetSyncServiceProvider)
          .consumePendingCompletions();
      if (pendingIds.isEmpty || !mounted) {
        return;
      }
      final completeUseCase = ref.read(completeMaintenanceTodayProvider);
      final now = ref.read(clockProvider)();
      for (final itemId in pendingIds) {
        await completeUseCase(itemId: itemId, completedAt: now);
      }
      if (mounted) {
        ref.read(dataRevisionProvider.notifier).bump();
      }
    } finally {
      _drainingWidgetQueue = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    _syncWindowsTitleBar(themeMode, MediaQuery.platformBrightnessOf(context));
    return MaterialApp.router(
      title: AppEnv.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: rawatLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}

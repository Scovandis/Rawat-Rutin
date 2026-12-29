import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rawat/core/services/windows_toast_scheduler.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/l10n/app_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Scheduler tanpa efek samping untuk pengujian Unit/Widget Test & Widget Preview.
class NoopReminderScheduler implements MaintenanceReminderScheduler {
  const NoopReminderScheduler();

  @override
  void setPreferredLanguageCode(String? languageCode) {}

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {}

  @override
  Future<void> cancelForItem(String itemId) async {}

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
  Future<int> pendingCount() async => 0;
}

/// Implementasi pengingat bertahap H-3 (persiapan) & Hari-H (eksekusi) via LocalNotifications.
class LocalNotificationServiceImpl implements MaintenanceReminderScheduler {
  LocalNotificationServiceImpl([
    FlutterLocalNotificationsPlugin? plugin,
    WindowsToastScheduler? windowsScheduler,
  ])  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _windowsScheduler = windowsScheduler ?? WindowsToastScheduler();

  static const String _channelId = 'rawat_maintenance_channel';
  static const int testNotificationId = 2000000001;
  static const int sampleAlarmNotificationId = 2000000002;

  final FlutterLocalNotificationsPlugin _plugin;
  final WindowsToastScheduler _windowsScheduler;
  bool _initialized = false;
  bool _permissionRequested = false;
  String? _preferredLanguageCode;
  Future<void> _reconcileQueue = Future<void>.value();

  bool get _useWindowsToast => !kIsWeb && Platform.isWindows;

  @override
  void setPreferredLanguageCode(String? languageCode) {
    _preferredLanguageCode = languageCode;
  }

  /// Resolves localized notification strings outside widget trees.
  static AppLocalizations resolveLocalizations(String? overrideLanguageCode) {
    final code = overrideLanguageCode?.isNotEmpty == true
        ? overrideLanguageCode!
        : PlatformDispatcher.instance.locale.languageCode;
    final matched = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == code,
    );
    return lookupAppLocalizations(Locale(matched ? code : 'id'));
  }

  /// Builds localized H-3 prep and due-day notification copy for an item.
  static ({({String title, String body}) prep, ({String title, String body}) due})
      buildNotificationContent(MaintenanceItem item, AppLocalizations l10n) {
    final prepBody = item.sparePartName != null &&
            item.sparePartName!.trim().isNotEmpty
        ? l10n.notifPrepBodyWithPart(item.sparePartName!)
        : l10n.notifPrepBodyNoPart;
    return (
      prep: (title: l10n.notifPrepTitle(item.name), body: prepBody),
      due: (
        title: l10n.notifDueTitle(item.name),
        body: l10n.notifDueBody(item.name),
      ),
    );
  }

  static int deterministicWarrantyId(String assetId) {
    var hash = 0x811c9dc5;
    for (final unit in ('warranty:$assetId').codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 1850000000 + (hash % 140000000) + 1;
  }

  static ({String title, String body}) buildWarrantyNotificationContent(
    AssetIdentity asset,
    AppLocalizations l10n,
  ) {
    return (
      title: l10n.notifWarrantyTitle(asset.name),
      body: l10n.notifWarrantyBody(asset.name),
    );
  }

  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    if (_useWindowsToast) {
      _initialized = await _windowsScheduler.ensureInitialized();
      return;
    }
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@drawable/ic_stat_rawat',
      );
      const darwinSettings = DarwinInitializationSettings();
      const windowsSettings = WindowsInitializationSettings(
        appName: 'RawatRutin',
        appUserModelId: 'com.rawat.rawat.desktop',
        guid: '7a9d3c1e-5b2f-4e8a-9c6d-1f4b8e2a3d7c',
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        windows: windowsSettings,
      );
      await _plugin.initialize(settings: initSettings);
      await _ensureChannelCreated(resolveLocalizations(_preferredLanguageCode));
      _initialized = true;
    } on Object catch (e) {
      debugPrint('Notification init skipped: $e');
      _initialized = false;
    }
  }

  Future<void> _ensureChannelCreated(AppLocalizations l10n) async {
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId,
          l10n.notifChannelName,
          description: l10n.notifChannelDesc,
          importance: Importance.high,
        ),
      );
    } on Object catch (e) {
      debugPrint('Notification channel creation skipped: $e');
    }
  }

  Future<void> _requestPermissionOnce() async {
    if (_permissionRequested || !_initialized) {
      return;
    }
    _permissionRequested = true;
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
    } on Object catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// Hash deterministik FNV-1a 32-bit yang stabil antar restart aplikasi
  /// dan dijamin aman di rentang signed 32-bit integer untuk ID H-3 & Hari-H.
  static int deterministicBaseId(String itemId) {
    var hash = 0x811c9dc5;
    for (final unit in itemId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return (hash % 900000000) + 1;
  }

  /// Konversi DateTime lokal ke TZDateTime UTC agar jadwal jam 08:30 lokal
  /// selalu akurat tanpa bergantung pada tz.local yang default-nya UTC.
  static tz.TZDateTime toSafeUtcSchedule(DateTime localTarget) {
    return tz.TZDateTime.fromMillisecondsSinceEpoch(
      tz.UTC,
      localTarget.millisecondsSinceEpoch,
    );
  }

  @override
  Future<void> cancelForItem(String itemId) async {
    await ensureInitialized();
    if (!_initialized) {
      return;
    }
    final baseId = deterministicBaseId(itemId);
    if (_useWindowsToast) {
      await _windowsScheduler.cancelIds(<int>[baseId * 2, baseId * 2 + 1]);
      return;
    }
    try {
      await _plugin.cancel(id: baseId * 2);
      await _plugin.cancel(id: baseId * 2 + 1);
    } on Object catch (e) {
      debugPrint('Notification cancel failed for $itemId: $e');
    }
  }

  @override
  Future<void> cancelWarrantyForAsset(String assetId) async {
    await ensureInitialized();
    if (!_initialized) {
      return;
    }
    final id = deterministicWarrantyId(assetId);
    if (_useWindowsToast) {
      await _windowsScheduler.cancelIds(<int>[id]);
      return;
    }
    try {
      await _plugin.cancel(id: id);
    } on Object catch (e) {
      debugPrint('Warranty notification cancel failed for $assetId: $e');
    }
  }

  @override
  Future<void> scheduleWarrantyForAsset(AssetIdentity asset) async {
    await ensureInitialized();
    if (!_initialized) {
      return;
    }
    await cancelWarrantyForAsset(asset.id);
    final expiry = asset.warrantyExpiresAt;
    if (expiry == null) {
      return;
    }
    await _requestPermissionOnce();
    final now = DateTime.now();
    final h30Morning = DateTime(expiry.year, expiry.month, expiry.day, 8, 30)
        .subtract(const Duration(days: 30));
    if (!h30Morning.isAfter(now)) {
      return;
    }
    final l10n = resolveLocalizations(_preferredLanguageCode);
    final content = buildWarrantyNotificationContent(asset, l10n);
    if (_useWindowsToast) {
      await _windowsScheduler.scheduleToast(
        id: deterministicWarrantyId(asset.id),
        title: content.title,
        body: content.body,
        scheduledAt: h30Morning,
      );
      return;
    }
    final details = _buildNotificationDetails(l10n);
    try {
      await _plugin.zonedSchedule(
        id: deterministicWarrantyId(asset.id),
        title: content.title,
        body: content.body,
        scheduledDate: toSafeUtcSchedule(h30Morning),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on Object catch (e) {
      debugPrint('Warranty notification schedule skipped for ${asset.id}: $e');
    }
  }

  @override
  Future<void> reconcileAll(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  }) {
    _reconcileQueue = _reconcileQueue.then((_) async {
      await ensureInitialized();
      if (!_initialized) {
        return;
      }
      if (_useWindowsToast) {
        final now = DateTime.now();
        final l10n = resolveLocalizations(_preferredLanguageCode);
        final batch = <WindowsScheduledToastEntry>[];
        for (final item in items) {
          if (item.triggerType != TriggerType.time) {
            continue;
          }
          final due = item.effectiveDueDate;
          final dueMorning = DateTime(due.year, due.month, due.day, 8, 30);
          final prepMorning = dueMorning.subtract(const Duration(days: 3));
          final content = buildNotificationContent(item, l10n);
          final baseId = deterministicBaseId(item.id);
          if (prepMorning.isAfter(now) && item.intervalValue >= 5) {
            batch.add((
              id: baseId * 2,
              title: content.prep.title,
              body: content.prep.body,
              scheduledAt: prepMorning,
              isAlarm: false,
            ));
          }
          if (dueMorning.isAfter(now)) {
            batch.add((
              id: baseId * 2 + 1,
              title: content.due.title,
              body: content.due.body,
              scheduledAt: dueMorning,
              isAlarm: false,
            ));
          }
        }
        for (final asset in assets) {
          final expiry = asset.warrantyExpiresAt;
          if (expiry == null) {
            continue;
          }
          final h30Morning = DateTime(
            expiry.year,
            expiry.month,
            expiry.day,
            8,
            30,
          ).subtract(const Duration(days: 30));
          if (h30Morning.isAfter(now)) {
            final content = buildWarrantyNotificationContent(asset, l10n);
            batch.add((
              id: deterministicWarrantyId(asset.id),
              title: content.title,
              body: content.body,
              scheduledAt: h30Morning,
              isAlarm: false,
            ));
          }
        }
        await _windowsScheduler.reconcileBatch(batch);
        return;
      }
      await _requestPermissionOnce();
      await _ensureChannelCreated(resolveLocalizations(_preferredLanguageCode));
      try {
        await _plugin.cancelAll();
      } on Object catch (e) {
        debugPrint('Notification cancelAll failed: $e');
      }
      for (final item in items) {
        await scheduleForItem(item);
      }
      for (final asset in assets) {
        await scheduleWarrantyForAsset(asset);
      }
    });
    return _reconcileQueue;
  }

  NotificationDetails _buildNotificationDetails(
    AppLocalizations l10n, {
    bool isAlarm = false,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.notifChannelName,
        channelDescription: l10n.notifChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
      windows: isAlarm
          ? WindowsNotificationDetails(
              scenario: WindowsNotificationScenario.alarm,
              actions: <WindowsAction>[
                WindowsAction(
                  content: l10n.tourDoneButton,
                  arguments: 'dismiss',
                ),
              ],
            )
          : const WindowsNotificationDetails(),
    );
  }

  @override
  Future<bool> sendTestNotification() async {
    await ensureInitialized();
    if (!_initialized) {
      return false;
    }
    final l10n = resolveLocalizations(_preferredLanguageCode);
    if (_useWindowsToast) {
      return _windowsScheduler.showToast(
        id: testNotificationId,
        title: l10n.notifTestTitle,
        body: l10n.notifTestBody,
      );
    }
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
      final enabled = await androidImpl?.areNotificationsEnabled();
      if (enabled == false) {
        return false;
      }
      await _ensureChannelCreated(l10n);
      await _plugin.show(
        id: testNotificationId,
        title: l10n.notifTestTitle,
        body: l10n.notifTestBody,
        notificationDetails: _buildNotificationDetails(l10n),
      );
      return true;
    } on Object catch (e) {
      debugPrint('Test notification failed: $e');
      return false;
    }
  }

  @override
  Future<int> pendingCount() async {
    await ensureInitialized();
    if (!_initialized) {
      return 0;
    }
    if (_useWindowsToast) {
      return _windowsScheduler.pendingCount();
    }
    try {
      final requests = await _plugin.pendingNotificationRequests();
      return requests.length;
    } on Object catch (e) {
      debugPrint('Pending notification query failed: $e');
      return 0;
    }
  }

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {
    await ensureInitialized();
    if (!_initialized || item.triggerType != TriggerType.time) {
      return;
    }
    await _requestPermissionOnce();
    await cancelForItem(item.id);

    final now = DateTime.now();
    final due = item.effectiveDueDate;
    final dueMorning = DateTime(due.year, due.month, due.day, 8, 30);
    final prepMorning = dueMorning.subtract(const Duration(days: 3));

    final l10n = resolveLocalizations(_preferredLanguageCode);
    final content = buildNotificationContent(item, l10n);
    final baseId = deterministicBaseId(item.id);

    if (_useWindowsToast) {
      if (prepMorning.isAfter(now) && item.intervalValue >= 5) {
        await _windowsScheduler.scheduleToast(
          id: baseId * 2,
          title: content.prep.title,
          body: content.prep.body,
          scheduledAt: prepMorning,
        );
      }
      if (dueMorning.isAfter(now)) {
        await _windowsScheduler.scheduleToast(
          id: baseId * 2 + 1,
          title: content.due.title,
          body: content.due.body,
          scheduledAt: dueMorning,
        );
      }
      return;
    }

    final details = _buildNotificationDetails(l10n);

    try {
      if (prepMorning.isAfter(now) && item.intervalValue >= 5) {
        await _plugin.zonedSchedule(
          id: baseId * 2,
          title: content.prep.title,
          body: content.prep.body,
          scheduledDate: toSafeUtcSchedule(prepMorning),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      if (dueMorning.isAfter(now)) {
        await _plugin.zonedSchedule(
          id: baseId * 2 + 1,
          title: content.due.title,
          body: content.due.body,
          scheduledDate: toSafeUtcSchedule(dueMorning),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on Object catch (e) {
      debugPrint('Notification schedule skipped for ${item.id}: $e');
    }
  }

  @override
  Future<bool> scheduleSampleItemReminder(
    MaintenanceItem item, {
    Duration delay = const Duration(seconds: 5),
  }) async {
    await ensureInitialized();
    if (!_initialized) {
      return false;
    }
    final l10n = resolveLocalizations(_preferredLanguageCode);
    final content = buildNotificationContent(item, l10n);
    final target = DateTime.now().add(delay);
    if (_useWindowsToast) {
      return _windowsScheduler.scheduleToast(
        id: sampleAlarmNotificationId,
        title: content.due.title,
        body: content.due.body,
        scheduledAt: target,
        isAlarm: true,
        dismissLabel: l10n.tourDoneButton,
      );
    }
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
      final enabled = await androidImpl?.areNotificationsEnabled();
      if (enabled == false) {
        return false;
      }
      await _ensureChannelCreated(l10n);
      final details = _buildNotificationDetails(l10n, isAlarm: true);
      await _plugin.zonedSchedule(
        id: sampleAlarmNotificationId,
        title: content.due.title,
        body: content.due.body,
        scheduledDate: toSafeUtcSchedule(target),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      return true;
    } on Object catch (e) {
      debugPrint('Sample alarm schedule failed for ${item.id}: $e');
      return false;
    }
  }
}

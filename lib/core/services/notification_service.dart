import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Scheduler tanpa efek samping untuk pengujian Unit/Widget Test & Widget Preview.
class NoopReminderScheduler implements MaintenanceReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {}

  @override
  Future<void> cancelForItem(String itemId) async {}

  @override
  Future<void> reconcileAll(List<MaintenanceItem> items) async {}
}

/// Implementasi pengingat bertahap H-3 (persiapan) & Hari-H (eksekusi) via LocalNotifications.
class LocalNotificationServiceImpl implements MaintenanceReminderScheduler {
  LocalNotificationServiceImpl([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _permissionRequested = false;

  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } on Object catch (e) {
      debugPrint('Notification init skipped: $e');
      _initialized = false;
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
    if (!_initialized) {
      return;
    }
    try {
      final baseId = deterministicBaseId(itemId);
      await _plugin.cancel(id: baseId * 2);
      await _plugin.cancel(id: baseId * 2 + 1);
    } on Object catch (e) {
      debugPrint('Notification cancel failed for $itemId: $e');
    }
  }

  @override
  Future<void> reconcileAll(List<MaintenanceItem> items) async {
    await ensureInitialized();
    if (!_initialized) {
      return;
    }
    await _requestPermissionOnce();
    try {
      await _plugin.cancelAll();
    } on Object catch (e) {
      debugPrint('Notification cancelAll failed: $e');
    }
    for (final item in items) {
      await scheduleForItem(item);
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

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rawat_maintenance_channel',
        'Pengingat Perawatan Barang',
        channelDescription:
            'Pengingat bertahap H-3 persiapan dan Hari-H jadwal perawatan barang.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    final baseId = deterministicBaseId(item.id);

    try {
      // 1. Notifikasi H-3: Persiapan beli sparepart / hubungi teknisi
      if (prepMorning.isAfter(now) && item.intervalValue >= 5) {
        await _plugin.zonedSchedule(
          id: baseId * 2,
          title: 'Persiapan H-3: ${item.name}',
          body: item.sparePartName != null
              ? '3 hari lagi jadwal perawatan. Siapkan ${item.sparePartName}!'
              : '3 hari lagi waktunya perawatan. Siapkan jadwal/teknisi dari sekarang.',
          scheduledDate: toSafeUtcSchedule(prepMorning),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      // 2. Notifikasi Hari-H: Waktunya eksekusi
      if (dueMorning.isAfter(now)) {
        await _plugin.zonedSchedule(
          id: baseId * 2 + 1,
          title: 'Waktunya Rawat: ${item.name}',
          body:
              'Hari ini jadwal perawatan ${item.name}. Ketuk "Selesai Hari Ini" setelah dikerjakan.',
          scheduledDate: toSafeUtcSchedule(dueMorning),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on Object catch (e) {
      debugPrint('Notification schedule skipped for ${item.id}: $e');
    }
  }
}

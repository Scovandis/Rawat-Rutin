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
}

/// Implementasi pengingat bertahap H-3 (persiapan) & Hari-H (eksekusi) via LocalNotifications.
class LocalNotificationServiceImpl implements MaintenanceReminderScheduler {
  LocalNotificationServiceImpl([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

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
    } on Object {
      // Tetap lanjutkan aplikasi meski platform tidak mendukung notifikasi (misal saat test).
      _initialized = false;
    }
  }

  int _baseIdFor(String itemId) => itemId.hashCode.abs() % 1000000;

  @override
  Future<void> cancelForItem(String itemId) async {
    if (!_initialized) {
      return;
    }
    try {
      final baseId = _baseIdFor(itemId);
      await _plugin.cancel(id: baseId * 2);
      await _plugin.cancel(id: baseId * 2 + 1);
    } on Object {
      // Abaikan kegagalan pembatalan notifikasi OS non-kritis.
    }
  }

  @override
  Future<void> scheduleForItem(MaintenanceItem item) async {
    await ensureInitialized();
    if (!_initialized || item.triggerType != TriggerType.time) {
      return;
    }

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

    final baseId = _baseIdFor(item.id);

    try {
      // 1. Notifikasi H-3: Persiapan beli sparepart / hubungi teknisi
      if (prepMorning.isAfter(now) && item.intervalValue >= 5) {
        await _plugin.zonedSchedule(
          id: baseId * 2,
          title: 'Persiapan H-3: ${item.name}',
          body: item.sparePartName != null
              ? '3 hari lagi jadwal perawatan. Siapkan ${item.sparePartName}!'
              : '3 hari lagi waktunya perawatan. Siapkan jadwal/teknisi dari sekarang.',
          scheduledDate: tz.TZDateTime.from(prepMorning, tz.local),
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
          scheduledDate: tz.TZDateTime.from(dueMorning, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on Object {
      // Jangan gagalkan penyimpanan data lokal apabila izin alarm belum diberikan pengguna.
    }
  }
}

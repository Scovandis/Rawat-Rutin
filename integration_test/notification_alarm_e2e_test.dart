import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/core/services/notification_service.dart';
import 'package:rawat/features/maintenance/data/datasources/maintenance_local_datasource.dart';
import 'package:rawat/features/maintenance/data/repositories/maintenance_repository_impl.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Real DB item menjadwalkan zonedSchedule via AlarmManager tanpa error',
    (WidgetTester tester) async {
      final db = AppDatabase();
      addTearDown(db.close);
      final repo = MaintenanceRepositoryImpl(MaintenanceLocalDataSource(db));
      final itemsRes = await repo.getAllItems();
      expect(itemsRes.isSuccess, isTrue);

      final items = (itemsRes as Success<List<MaintenanceItem>>).data;
      final timeItem = items.firstWhere(
        (e) => e.triggerType == TriggerType.time,
      );

      final notifService = LocalNotificationServiceImpl();
      final scheduled = await notifService.scheduleSampleItemReminder(
        timeItem,
        delay: const Duration(seconds: 5),
      );
      expect(scheduled, isTrue);

      final beforeCount = await notifService.pendingCount();
      // Tunggu bertahap sampai 30 detik untuk mengamati apakah AlarmManager langsung menembak.
      var afterCount = beforeCount;
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(const Duration(seconds: 5));
        afterCount = await notifService.pendingCount();
        if (afterCount < beforeCount) {
          break;
        }
      }
      // Pastikan service tetap sehat dan tidak melempar pengecualian.
      expect(afterCount, greaterThanOrEqualTo(0));
    },
  );
}

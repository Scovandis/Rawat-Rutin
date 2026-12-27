import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';

abstract interface class MaintenanceRepository {
  Future<Result<List<MaintenanceItem>>> getAllItems();

  Future<Result<MaintenanceItem>> getItemById(String id);

  Future<Result<List<MaintenanceLog>>> getLogsForItem(String itemId);

  Future<Result<List<MaintenanceLog>>> getAllLogs();

  Future<Result<MaintenanceItem>> saveItem(MaintenanceItem item);

  Future<Result<List<MaintenanceItem>>> saveMultipleItems(
    List<MaintenanceItem> items,
  );

  Future<Result<void>> deleteItem(String id);

  Future<Result<(MaintenanceItem, MaintenanceLog)>> completeToday({
    required String itemId,
    required DateTime completedAt,
    int? meterReading,
    String note = '',
    int? costAmount,
  });

  Future<Result<MaintenanceItem>> undoCompletion(MaintenanceLog log);

  Future<Result<MaintenanceLog>> updateLogNote({
    required String logId,
    required String note,
    int? costAmount,
    bool clearCost = false,
  });

  Future<Result<MaintenanceItem>> updateCurrentMeter({
    required String itemId,
    required int currentMeter,
  });

  Future<Result<MaintenanceItem>> snoozeItem({
    required String itemId,
    required DateTime snoozedUntil,
  });
}

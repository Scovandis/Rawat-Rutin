import 'package:rawat/core/database/models/maintenance_item_model.dart';
import 'package:rawat/core/database/models/maintenance_log_model.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/data/datasources/maintenance_local_datasource.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/maintenance/domain/repositories/maintenance_repository.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  const MaintenanceRepositoryImpl(this._localDataSource);

  final MaintenanceLocalDataSource _localDataSource;

  @override
  Future<Result<List<MaintenanceItem>>> getAllItems() async {
    try {
      final models = await _localDataSource.fetchAllItems();
      return Success(
        models.map((m) => m.toEntity()).toList(growable: false),
      );
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat daftar perawatan barang.',
          cause: e,
          code: FailureCode.databaseLoadItems,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceItem>> getItemById(String id) async {
    try {
      final model = await _localDataSource.fetchItemById(id);
      if (model == null) {
        return const Error(
          DatabaseFailure(
            'Data barang tidak ditemukan.',
            code: FailureCode.itemNotFound,
          ),
        );
      }
      return Success(model.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat detail barang.',
          cause: e,
          code: FailureCode.databaseLoadDetail,
        ),
      );
    }
  }

  @override
  Future<Result<List<MaintenanceLog>>> getLogsForItem(String itemId) async {
    try {
      final logs = await _localDataSource.fetchLogsForItem(itemId);
      return Success(
        logs.map((l) => l.toEntity()).toList(growable: false),
      );
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat riwayat servis.',
          cause: e,
          code: FailureCode.databaseLoadLogs,
        ),
      );
    }
  }

  @override
  Future<Result<List<MaintenanceLog>>> getAllLogs() async {
    try {
      final logs = await _localDataSource.fetchAllLogs();
      return Success(
        logs.map((l) => l.toEntity()).toList(growable: false),
      );
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat riwayat servis.',
          cause: e,
          code: FailureCode.databaseLoadLogs,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceItem>> saveItem(MaintenanceItem item) async {
    try {
      final model = MaintenanceItemModel.fromEntity(item);
      await _localDataSource.upsertItem(model);
      return Success(item);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menyimpan data barang.',
          cause: e,
          code: FailureCode.databaseSaveItem,
        ),
      );
    }
  }

  @override
  Future<Result<List<MaintenanceItem>>> saveMultipleItems(
    List<MaintenanceItem> items,
  ) async {
    try {
      final models = items
          .map(MaintenanceItemModel.fromEntity)
          .toList(growable: false);
      await _localDataSource.upsertItemsBatch(models);
      return Success(items);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menyimpan data barang.',
          cause: e,
          code: FailureCode.databaseSaveItem,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteItem(String id) async {
    try {
      await _localDataSource.deleteItem(id);
      return const Success(null);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menghapus barang.',
          cause: e,
          code: FailureCode.databaseDeleteItem,
        ),
      );
    }
  }

  @override
  Future<Result<(MaintenanceItem, MaintenanceLog)>> completeToday({
    required String itemId,
    required DateTime completedAt,
    int? meterReading,
    String note = '',
    int? costAmount,
  }) async {
    try {
      final (itemModel, logModel) = await _localDataSource.recordCompletion(
        itemId: itemId,
        completedAt: completedAt,
        meterReading: meterReading,
        note: note,
        costAmount: costAmount,
      );
      return Success((itemModel.toEntity(), logModel.toEntity()));
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal mencatat penyelesaian perawatan.',
          cause: e,
          code: FailureCode.databaseComplete,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceItem>> undoCompletion(MaintenanceLog log) async {
    try {
      final restored = await _localDataSource.undoCompletion(
        MaintenanceLogModel.fromEntity(log),
      );
      return Success(restored.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal membatalkan pencatatan servis.',
          cause: e,
          code: FailureCode.databaseUndo,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceLog>> updateLogNote({
    required String logId,
    required String note,
    int? costAmount,
    bool clearCost = false,
  }) async {
    try {
      final updated = await _localDataSource.updateLogNote(
        logId: logId,
        note: note,
        costAmount: costAmount,
        clearCost: clearCost,
      );
      return Success(updated.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memperbarui catatan servis.',
          cause: e,
          code: FailureCode.databaseUpdateNote,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceItem>> updateCurrentMeter({
    required String itemId,
    required int currentMeter,
  }) async {
    try {
      final updated = await _localDataSource.updateCurrentMeter(
        itemId: itemId,
        currentMeter: currentMeter,
      );
      return Success(updated.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memperbarui angka meter.',
          cause: e,
          code: FailureCode.databaseUpdateMeter,
        ),
      );
    }
  }

  @override
  Future<Result<MaintenanceItem>> snoozeItem({
    required String itemId,
    required DateTime snoozedUntil,
  }) async {
    try {
      final updated = await _localDataSource.updateSnoozedUntil(
        itemId: itemId,
        snoozedUntilMs: snoozedUntil.millisecondsSinceEpoch,
      );
      return Success(updated.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menunda pengingat perawatan.',
          cause: e,
          code: FailureCode.databaseSnooze,
        ),
      );
    }
  }
}

import 'package:drift/drift.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/database/models/maintenance_item_model.dart';
import 'package:rawat/core/database/models/maintenance_log_model.dart';
import 'package:uuid/uuid.dart';

class MaintenanceLocalDataSource {
  MaintenanceLocalDataSource(this._db, [Uuid? uuid])
      : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<MaintenanceItemModel>> fetchAllItems() async {
    final rows = await _db
        .customSelect('SELECT * FROM maintenance_items')
        .get();
    return rows
        .map((QueryRow row) => MaintenanceItemModel.fromMap(row.data))
        .toList(growable: false);
  }

  Future<MaintenanceItemModel?> fetchItemById(String id) async {
    final rows = await _db.customSelect(
      'SELECT * FROM maintenance_items WHERE id = ? LIMIT 1',
      variables: <Variable<Object>>[Variable.withString(id)],
    ).get();
    if (rows.isEmpty) {
      return null;
    }
    return MaintenanceItemModel.fromMap(rows.first.data);
  }

  Future<List<MaintenanceLogModel>> fetchLogsForItem(String itemId) async {
    final rows = await _db.customSelect(
      '''
      SELECT * FROM maintenance_logs
      WHERE item_id = ?
      ORDER BY completed_at_ms DESC
      ''',
      variables: <Variable<Object>>[Variable.withString(itemId)],
    ).get();
    return rows
        .map((QueryRow row) => MaintenanceLogModel.fromMap(row.data))
        .toList(growable: false);
  }

  Future<List<MaintenanceLogModel>> fetchAllLogs() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM maintenance_logs ORDER BY completed_at_ms DESC',
        )
        .get();
    return rows
        .map((QueryRow row) => MaintenanceLogModel.fromMap(row.data))
        .toList(growable: false);
  }

  Future<void> upsertItem(MaintenanceItemModel model) async {
    await _db.customStatement(
      '''
      INSERT INTO maintenance_items (
        id, name, category, scope, assignee_name, trigger_type,
        interval_value, unit_label, last_completed_at_ms,
        last_completed_meter, current_meter, tech_spec_note,
        spare_part_name, snoozed_until_ms, asset_id
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        name = excluded.name,
        category = excluded.category,
        scope = excluded.scope,
        assignee_name = excluded.assignee_name,
        trigger_type = excluded.trigger_type,
        interval_value = excluded.interval_value,
        unit_label = excluded.unit_label,
        last_completed_at_ms = excluded.last_completed_at_ms,
        last_completed_meter = excluded.last_completed_meter,
        current_meter = excluded.current_meter,
        tech_spec_note = excluded.tech_spec_note,
        spare_part_name = excluded.spare_part_name,
        snoozed_until_ms = excluded.snoozed_until_ms,
        asset_id = excluded.asset_id
      ''',
      <Object?>[
        model.id,
        model.name,
        model.category,
        model.scope,
        model.assigneeName,
        model.triggerType,
        model.intervalValue,
        model.unitLabel,
        model.lastCompletedAtMs,
        model.lastCompletedMeter,
        model.currentMeter,
        model.techSpecNote,
        model.sparePartName,
        model.snoozedUntilMs,
        model.assetId,
      ],
    );
  }

  Future<void> upsertItemsBatch(List<MaintenanceItemModel> models) async {
    await _db.transaction(() async {
      for (final model in models) {
        await upsertItem(model);
      }
    });
  }

  Future<void> deleteItem(String id) async {
    await _db.transaction(() async {
      await _db.customStatement(
        'DELETE FROM maintenance_logs WHERE item_id = ?',
        <Object?>[id],
      );
      await _db.customStatement(
        'DELETE FROM shopping_checks WHERE item_id = ?',
        <Object?>[id],
      );
      await _db.customStatement(
        'DELETE FROM maintenance_items WHERE id = ?',
        <Object?>[id],
      );
    });
  }

  Future<(MaintenanceItemModel, MaintenanceLogModel)> recordCompletion({
    required String itemId,
    required DateTime completedAt,
    int? meterReading,
    String note = '',
    int? costAmount,
  }) async {
    return _db.transaction(() async {
      final current = await fetchItemById(itemId);
      if (current == null) {
        throw StateError('Barang tidak ditemukan: $itemId');
      }

      final currentEntity = current.toEntity();
      final resolvedMeter = meterReading ?? current.currentMeter;
      final completedMs = completedAt.millisecondsSinceEpoch;
      final dueAtCompletionMs =
          currentEntity.effectiveDueDate.millisecondsSinceEpoch;
      final wasSnoozed = current.snoozedUntilMs != null ? 1 : 0;

      final logModel = MaintenanceLogModel(
        id: _uuid.v4(),
        itemId: itemId,
        completedAtMs: completedMs,
        meterReading: current.triggerType == 'usage' ? resolvedMeter : null,
        note: note,
        previousLastCompletedAtMs: current.lastCompletedAtMs,
        previousLastCompletedMeter: current.lastCompletedMeter,
        costAmount: costAmount,
        dueAtCompletionMs: dueAtCompletionMs,
        wasSnoozed: wasSnoozed,
      );

      final updatedItem = MaintenanceItemModel(
        id: current.id,
        name: current.name,
        category: current.category,
        scope: current.scope,
        assigneeName: current.assigneeName,
        triggerType: current.triggerType,
        intervalValue: current.intervalValue,
        unitLabel: current.unitLabel,
        lastCompletedAtMs: completedMs,
        lastCompletedMeter:
            current.triggerType == 'usage' ? resolvedMeter : 0,
        currentMeter: current.triggerType == 'usage' ? resolvedMeter : 0,
        techSpecNote: current.techSpecNote,
        sparePartName: current.sparePartName,
        snoozedUntilMs: null,
        assetId: current.assetId,
      );

      await upsertItem(updatedItem);

      await _db.customStatement(
        '''
        INSERT INTO maintenance_logs (
          id, item_id, completed_at_ms, meter_reading, note,
          previous_last_completed_at_ms, previous_last_completed_meter,
          cost_amount, due_at_completion_ms, was_snoozed
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        <Object?>[
          logModel.id,
          logModel.itemId,
          logModel.completedAtMs,
          logModel.meterReading,
          logModel.note,
          logModel.previousLastCompletedAtMs,
          logModel.previousLastCompletedMeter,
          logModel.costAmount,
          logModel.dueAtCompletionMs,
          logModel.wasSnoozed,
        ],
      );

      // Reset checklist belanja sparepart untuk siklus baru berikutnya.
      await _db.customStatement(
        'DELETE FROM shopping_checks WHERE item_id = ?',
        <Object?>[itemId],
      );

      return (updatedItem, logModel);
    });
  }

  Future<MaintenanceItemModel> undoCompletion(MaintenanceLogModel log) async {
    return _db.transaction(() async {
      final current = await fetchItemById(log.itemId);
      if (current == null) {
        throw StateError('Barang tidak ditemukan: ${log.itemId}');
      }

      final restored = MaintenanceItemModel(
        id: current.id,
        name: current.name,
        category: current.category,
        scope: current.scope,
        assigneeName: current.assigneeName,
        triggerType: current.triggerType,
        intervalValue: current.intervalValue,
        unitLabel: current.unitLabel,
        lastCompletedAtMs: log.previousLastCompletedAtMs,
        lastCompletedMeter: log.previousLastCompletedMeter,
        currentMeter: current.currentMeter,
        techSpecNote: current.techSpecNote,
        sparePartName: current.sparePartName,
        snoozedUntilMs: current.snoozedUntilMs,
        assetId: current.assetId,
      );

      await upsertItem(restored);
      await _db.customStatement(
        'DELETE FROM maintenance_logs WHERE id = ?',
        <Object?>[log.id],
      );
      return restored;
    });
  }

  Future<MaintenanceLogModel> updateLogNote({
    required String logId,
    required String note,
    int? costAmount,
    bool clearCost = false,
  }) async {
    if (clearCost) {
      await _db.customStatement(
        'UPDATE maintenance_logs SET note = ?, cost_amount = NULL WHERE id = ?',
        <Object?>[note, logId],
      );
    } else {
      await _db.customStatement(
        'UPDATE maintenance_logs SET note = ?, cost_amount = COALESCE(?, cost_amount) WHERE id = ?',
        <Object?>[note, costAmount, logId],
      );
    }
    final rows = await _db.customSelect(
      'SELECT * FROM maintenance_logs WHERE id = ? LIMIT 1',
      variables: <Variable<Object>>[Variable.withString(logId)],
    ).get();
    if (rows.isEmpty) {
      throw StateError('Riwayat servis tidak ditemukan: $logId');
    }
    return MaintenanceLogModel.fromMap(rows.first.data);
  }

  Future<MaintenanceItemModel> updateCurrentMeter({
    required String itemId,
    required int currentMeter,
  }) async {
    await _db.customStatement(
      'UPDATE maintenance_items SET current_meter = ? WHERE id = ?',
      <Object?>[currentMeter, itemId],
    );
    final updated = await fetchItemById(itemId);
    if (updated == null) {
      throw StateError('Barang tidak ditemukan: $itemId');
    }
    return updated;
  }

  Future<MaintenanceItemModel> updateSnoozedUntil({
    required String itemId,
    required int snoozedUntilMs,
  }) async {
    await _db.customStatement(
      'UPDATE maintenance_items SET snoozed_until_ms = ? WHERE id = ?',
      <Object?>[snoozedUntilMs, itemId],
    );
    final updated = await fetchItemById(itemId);
    if (updated == null) {
      throw StateError('Barang tidak ditemukan: $itemId');
    }
    return updated;
  }
}

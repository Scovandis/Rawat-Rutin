import 'dart:convert';

import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<(String jsonPayload, BackupSummary summary)>> exportBackupJson(
    DateTime now,
  ) async {
    try {
      final itemRows = await _db
          .customSelect('SELECT * FROM maintenance_items')
          .get();
      final logRows = await _db
          .customSelect('SELECT * FROM maintenance_logs')
          .get();
      final checkRows = await _db
          .customSelect('SELECT * FROM shopping_checks')
          .get();

      final payloadMap = <String, Object?>{
        'app': 'RawatRutin',
        'schema_version': 1,
        'exported_at_ms': now.millisecondsSinceEpoch,
        'items': itemRows.map((r) => r.data).toList(growable: false),
        'logs': logRows.map((r) => r.data).toList(growable: false),
        'shopping_checks': checkRows.map((r) => r.data).toList(growable: false),
      };

      const encoder = JsonEncoder.withIndent('  ');
      final jsonString = encoder.convert(payloadMap);
      final summary = BackupSummary(
        exportedAt: now,
        itemCount: itemRows.length,
        logCount: logRows.length,
      );
      return Success((jsonString, summary));
    } on Object catch (e) {
      return Error(
        BackupFailure('Gagal mengekspor cadangan data JSON.', cause: e),
      );
    }
  }

  @override
  Future<Result<BackupSummary>> importBackupJson(String jsonPayload) async {
    try {
      final trimmed = jsonPayload.trim();
      if (trimmed.isEmpty) {
        return const Error(
          BackupFailure('Data JSON kosong. Tempel isi cadangan terlebih dahulu.'),
        );
      }

      final Object? decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, Object?>) {
        return const Error(
          BackupFailure('Format JSON tidak dikenali sebagai cadangan RawatRutin.'),
        );
      }

      final schemaVersion = decoded['schema_version'];
      final rawItems = decoded['items'];
      final rawLogs = decoded['logs'];
      final rawChecks = decoded['shopping_checks'];

      if (schemaVersion is! int || rawItems is! List<Object?>) {
        return const Error(
          BackupFailure('Struktur cadangan tidak lengkap atau versi tidak valid.'),
        );
      }

      final logsList = rawLogs is List<Object?> ? rawLogs : const <Object?>[];
      final checksList =
          rawChecks is List<Object?> ? rawChecks : const <Object?>[];

      await _db.transaction(() async {
        await _db.customStatement('DELETE FROM maintenance_logs');
        await _db.customStatement('DELETE FROM shopping_checks');
        await _db.customStatement('DELETE FROM maintenance_items');

        for (final entry in rawItems) {
          if (entry is! Map<String, Object?>) {
            throw const FormatException('Item cadangan tidak valid.');
          }
          await _db.customStatement(
            '''
            INSERT INTO maintenance_items (
              id, name, category, scope, assignee_name, trigger_type,
              interval_value, unit_label, last_completed_at_ms,
              last_completed_meter, current_meter, tech_spec_note,
              spare_part_name, snoozed_until_ms
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            <Object?>[
              entry['id']! as String,
              entry['name']! as String,
              entry['category']! as String,
              entry['scope']! as String,
              entry['assignee_name'] as String?,
              entry['trigger_type']! as String,
              (entry['interval_value']! as num).toInt(),
              entry['unit_label']! as String,
              (entry['last_completed_at_ms']! as num).toInt(),
              (entry['last_completed_meter'] as num?)?.toInt() ?? 0,
              (entry['current_meter'] as num?)?.toInt() ?? 0,
              (entry['tech_spec_note'] as String?) ?? '',
              entry['spare_part_name'] as String?,
              (entry['snoozed_until_ms'] as num?)?.toInt(),
            ],
          );
        }

        for (final entry in logsList) {
          if (entry is! Map<String, Object?>) {
            continue;
          }
          await _db.customStatement(
            '''
            INSERT INTO maintenance_logs (
              id, item_id, completed_at_ms, meter_reading, note,
              previous_last_completed_at_ms, previous_last_completed_meter
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ''',
            <Object?>[
              entry['id']! as String,
              entry['item_id']! as String,
              (entry['completed_at_ms']! as num).toInt(),
              (entry['meter_reading'] as num?)?.toInt(),
              (entry['note'] as String?) ?? '',
              (entry['previous_last_completed_at_ms']! as num).toInt(),
              (entry['previous_last_completed_meter'] as num?)?.toInt() ?? 0,
            ],
          );
        }

        for (final entry in checksList) {
          if (entry is! Map<String, Object?>) {
            continue;
          }
          await _db.customStatement(
            'INSERT INTO shopping_checks (item_id, is_purchased) VALUES (?, ?)',
            <Object?>[
              entry['item_id']! as String,
              (entry['is_purchased'] as num?)?.toInt() ?? 0,
            ],
          );
        }
      });

      final exportedMs =
          (decoded['exported_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch;

      return Success(
        BackupSummary(
          exportedAt: DateTime.fromMillisecondsSinceEpoch(exportedMs),
          itemCount: rawItems.length,
          logCount: logsList.length,
        ),
      );
    } on Object catch (e) {
      return Error(
        BackupFailure(
          'Gagal memulihkan data. Pastikan teks JSON utuh dan benar.',
          cause: e,
        ),
      );
    }
  }
}

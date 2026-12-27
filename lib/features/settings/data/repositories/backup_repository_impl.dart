import 'dart:convert';
import 'dart:isolate';

import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/database/models/asset_identity_model.dart';
import 'package:rawat/core/database/models/maintenance_item_model.dart';
import 'package:rawat/core/database/models/maintenance_log_model.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/usecases/maintenance_usecases.dart';
import 'package:rawat/features/settings/domain/entities/backup_summary.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._db, [this._reminderScheduler]);

  static const int minSupportedSchemaVersion = 1;
  static const int currentSchemaVersion = 3;
  static const int _maxPayloadBytes = 5 * 1024 * 1024;

  final AppDatabase _db;
  final MaintenanceReminderScheduler? _reminderScheduler;

  static Future<String> _encodePayloadInIsolate(
    Map<String, Object?> payloadMap,
  ) {
    return Isolate.run<String>(
      () => const JsonEncoder.withIndent('  ').convert(payloadMap),
    );
  }

  static Future<Object?> _decodePayloadInIsolate(String trimmedJson) {
    return Isolate.run<Object?>(() => jsonDecode(trimmedJson));
  }

  @override
  Future<Result<(String jsonPayload, BackupSummary summary)>> exportBackupJson(
    DateTime now,
  ) async {
    try {
      final assetRows = await _db.customSelect('SELECT * FROM assets').get();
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
        'schema_version': currentSchemaVersion,
        'exported_at_ms': now.millisecondsSinceEpoch,
        'assets': assetRows
            .map((r) => Map<String, Object?>.of(r.data))
            .toList(growable: false),
        'items': itemRows
            .map((r) => Map<String, Object?>.of(r.data))
            .toList(growable: false),
        'logs': logRows
            .map((r) => Map<String, Object?>.of(r.data))
            .toList(growable: false),
        'shopping_checks': checkRows
            .map((r) => Map<String, Object?>.of(r.data))
            .toList(growable: false),
      };

      final jsonString = await _encodePayloadInIsolate(payloadMap);
      final summary = BackupSummary(
        exportedAt: now,
        itemCount: itemRows.length,
        logCount: logRows.length,
        assetCount: assetRows.length,
      );
      return Success((jsonString, summary));
    } on Object catch (e) {
      return Error(
        BackupFailure(
          'Gagal mengekspor cadangan data JSON.',
          cause: e,
          code: FailureCode.backupExport,
        ),
      );
    }
  }

  @override
  Future<Result<BackupSummary>> importBackupJson(
    String jsonPayload, {
    RestoreConflictMode mode = RestoreConflictMode.overwrite,
  }) async {
    try {
      final trimmed = jsonPayload.trim();
      if (trimmed.isEmpty) {
        return const Error(
          BackupFailure(
            'Data JSON kosong. Tempel isi cadangan terlebih dahulu.',
            code: FailureCode.backupEmpty,
          ),
        );
      }

      if (utf8.encode(trimmed).length > _maxPayloadBytes) {
        return const Error(
          BackupFailure(
            'Ukuran berkas cadangan melebihi batas aman 5 MB.',
            code: FailureCode.backupTooLarge,
          ),
        );
      }

      final Object? decoded = await _decodePayloadInIsolate(trimmed);
      if (decoded is! Map<String, Object?>) {
        return const Error(
          BackupFailure(
            'Format JSON tidak dikenali sebagai cadangan RawatRutin.',
            code: FailureCode.backupInvalidObject,
          ),
        );
      }

      final appTag = decoded['app'];
      if (appTag != null && appTag != 'RawatRutin') {
        return const Error(
          BackupFailure(
            'Cadangan bukan berasal dari aplikasi RawatRutin.',
            code: FailureCode.backupWrongApp,
          ),
        );
      }

      final rawSchemaVersion = decoded['schema_version'];
      if (rawSchemaVersion is! int ||
          rawSchemaVersion < minSupportedSchemaVersion ||
          rawSchemaVersion > currentSchemaVersion ||
          decoded['items'] is! List<Object?>) {
        return const Error(
          BackupFailure(
            'Struktur cadangan tidak lengkap atau versi skema tidak didukung.',
            code: FailureCode.backupUnsupportedSchema,
          ),
        );
      }

      final upgraded = upgradePayloadToCurrentSchema(
        decoded,
        rawSchemaVersion,
      );
      final rawAssets = upgraded['assets'];
      final rawItems = upgraded['items'];
      final rawLogs = upgraded['logs'];
      final rawChecks = upgraded['shopping_checks'];
      if (rawItems is! List<Object?>) {
        return const Error(
          BackupFailure(
            'Struktur cadangan tidak lengkap atau versi skema tidak didukung.',
            code: FailureCode.backupUnsupportedSchema,
          ),
        );
      }

      // Validasi penuh seluruh aset, item & log sebelum menyentuh transaksi database.
      final validatedAssets = <AssetIdentityModel>[];
      final validAssetIds = <String>{};
      if (rawAssets is List<Object?>) {
        for (final entry in rawAssets) {
          if (entry is! Map<String, Object?>) {
            return const Error(
              BackupFailure(
                'Terdapat entri aset tidak valid di dalam JSON.',
                code: FailureCode.backupInvalidEntry,
              ),
            );
          }
          final model = _parseAssetModel(entry);
          if (model == null) {
            return const Error(
              BackupFailure(
                'Kolom wajib aset ada yang rusak atau hilang.',
                code: FailureCode.backupCorruptColumns,
              ),
            );
          }
          if (!validAssetIds.add(model.id)) {
            return const Error(
              BackupFailure(
                'Terdapat ID aset duplikat di dalam JSON.',
                code: FailureCode.backupInvalidEntry,
              ),
            );
          }
          validatedAssets.add(model);
        }
      }
      final validatedItems = <MaintenanceItemModel>[];
      final validItemIds = <String>{};
      for (final entry in rawItems) {
        if (entry is! Map<String, Object?>) {
          return const Error(
            BackupFailure(
              'Terdapat entri barang tidak valid di dalam JSON.',
              code: FailureCode.backupInvalidEntry,
            ),
          );
        }
        final model = _parseItemModel(entry);
        if (model == null) {
          return const Error(
            BackupFailure(
              'Kolom wajib barang (id/nama/siklus/tanggal) ada yang rusak atau hilang.',
              code: FailureCode.backupCorruptColumns,
            ),
          );
        }
        if (!validItemIds.add(model.id)) {
          return const Error(
            BackupFailure(
              'Terdapat ID barang duplikat di dalam JSON.',
              code: FailureCode.backupInvalidEntry,
            ),
          );
        }
        validatedItems.add(model);
      }

      final validatedLogs = <MaintenanceLogModel>[];
      if (rawLogs is List<Object?>) {
        for (final entry in rawLogs) {
          if (entry is! Map<String, Object?>) {
            continue;
          }
          final logModel = _parseLogModel(entry);
          if (logModel != null && validItemIds.contains(logModel.itemId)) {
            validatedLogs.add(logModel);
          }
        }
      }

      final validatedChecks = <(String itemId, int isPurchased)>[];
      if (rawChecks is List<Object?>) {
        for (final entry in rawChecks) {
          if (entry is! Map<String, Object?>) {
            continue;
          }
          final itemId = entry['item_id'];
          final isPurchased = entry['is_purchased'];
          if (itemId is String && validItemIds.contains(itemId)) {
            validatedChecks.add((
              itemId,
              (isPurchased is num ? isPurchased.toInt() : 0) == 1 ? 1 : 0,
            ));
          }
        }
      }

      final isMerge = mode == RestoreConflictMode.merge;
      final insertVerb = isMerge ? 'INSERT OR IGNORE' : 'INSERT';

      await _db.transaction(() async {
        if (!isMerge) {
          await _db.customStatement('DELETE FROM maintenance_logs');
          await _db.customStatement('DELETE FROM shopping_checks');
          await _db.customStatement('DELETE FROM maintenance_items');
          await _db.customStatement('DELETE FROM assets');
        }

        for (final asset in validatedAssets) {
          await _db.customStatement(
            '''
            $insertVerb INTO assets (
              id, name, category, brand_model, storage_location, photo_path,
              custom_specs_json, purchase_date_ms, purchase_price, vendor_name,
              serial_number, warranty_expires_at_ms, receipt_photo_path
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            <Object?>[
              asset.id,
              asset.name,
              asset.category,
              asset.brandModel,
              asset.storageLocation,
              asset.photoPath,
              asset.customSpecsJson,
              asset.purchaseDateMs,
              asset.purchasePrice,
              asset.vendorName,
              asset.serialNumber,
              asset.warrantyExpiresAtMs,
              asset.receiptPhotoPath,
            ],
          );
        }

        for (final item in validatedItems) {
          await _db.customStatement(
            '''
            $insertVerb INTO maintenance_items (
              id, name, category, scope, assignee_name, trigger_type,
              interval_value, unit_label, last_completed_at_ms,
              last_completed_meter, current_meter, tech_spec_note,
              spare_part_name, snoozed_until_ms, asset_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            <Object?>[
              item.id,
              item.name,
              item.category,
              item.scope,
              item.assigneeName,
              item.triggerType,
              item.intervalValue,
              item.unitLabel,
              item.lastCompletedAtMs,
              item.lastCompletedMeter,
              item.currentMeter,
              item.techSpecNote,
              item.sparePartName,
              item.snoozedUntilMs,
              item.assetId,
            ],
          );
        }

        for (final log in validatedLogs) {
          await _db.customStatement(
            '''
            $insertVerb INTO maintenance_logs (
              id, item_id, completed_at_ms, meter_reading, note,
              previous_last_completed_at_ms, previous_last_completed_meter,
              cost_amount, due_at_completion_ms, was_snoozed
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''',
            <Object?>[
              log.id,
              log.itemId,
              log.completedAtMs,
              log.meterReading,
              log.note,
              log.previousLastCompletedAtMs,
              log.previousLastCompletedMeter,
              log.costAmount,
              log.dueAtCompletionMs,
              log.wasSnoozed,
            ],
          );
        }

        for (final (itemId, isPurchased) in validatedChecks) {
          await _db.customStatement(
            '$insertVerb INTO shopping_checks (item_id, is_purchased) VALUES (?, ?)',
            <Object?>[itemId, isPurchased],
          );
        }
      });

      // Jadwalkan ulang notifikasi HANYA setelah transaksi database berhasil commit.
      final allCurrentRows =
          await _db.customSelect('SELECT * FROM maintenance_items').get();
      final restoredEntities = allCurrentRows
          .map((row) => MaintenanceItemModel.fromMap(row.data).toEntity())
          .toList(growable: false);
      final allAssetRows = await _db.customSelect('SELECT * FROM assets').get();
      final restoredAssets = allAssetRows
          .map((row) => AssetIdentityModel.fromMap(row.data).toEntity())
          .toList(growable: false);
      await _reconcileNotificationsSafely(
        restoredEntities,
        assets: restoredAssets,
      );

      final exportedMs =
          (decoded['exported_at_ms'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch;

      return Success(
        BackupSummary(
          exportedAt: DateTime.fromMillisecondsSinceEpoch(exportedMs),
          itemCount: validatedItems.length,
          logCount: validatedLogs.length,
          assetCount: validatedAssets.length,
        ),
      );
    } on FormatException catch (e) {
      return Error(
        BackupFailure(
          'Teks JSON tidak valid. Periksa kembali tanda kurung atau kutip.',
          cause: e,
          code: FailureCode.backupMalformedJson,
        ),
      );
    } on Object catch (e) {
      return Error(
        BackupFailure(
          'Gagal memulihkan data. Pastikan teks JSON utuh dan benar.',
          cause: e,
          code: FailureCode.backupRestoreFailed,
        ),
      );
    }
  }

  /// Menaikkan payload backup lama ke [currentSchemaVersion] secara bertahap.
  static Map<String, Object?> upgradePayloadToCurrentSchema(
    Map<String, Object?> payload,
    int sourceVersion,
  ) {
    var working = Map<String, Object?>.of(payload);
    for (var version = sourceVersion; version < currentSchemaVersion; version++) {
      working = switch (version) {
        1 => _upgradeV1ToV2(working),
        2 => _upgradeV2ToV3(working),
        _ => working,
      };
    }
    return working;
  }

  static Map<String, Object?> _upgradeV2ToV3(Map<String, Object?> payload) {
    return <String, Object?>{
      ...payload,
      'schema_version': 3,
      'assets': payload['assets'] ?? const <Object?>[],
    };
  }

  static Map<String, Object?> _upgradeV1ToV2(Map<String, Object?> payload) {
    final normalizedItems = switch (payload['items']) {
      final List<Object?> items => items
          .map((entry) {
            if (entry is! Map<String, Object?>) {
              return entry;
            }
            return <String, Object?>{
              ...entry,
              'last_completed_meter': entry['last_completed_meter'] ?? 0,
              'current_meter': entry['current_meter'] ?? 0,
              'tech_spec_note': entry['tech_spec_note'] ?? '',
            };
          })
          .toList(growable: false),
      _ => payload['items'],
    };

    final normalizedLogs = switch (payload['logs']) {
      final List<Object?> logs => logs
          .map((entry) {
            if (entry is! Map<String, Object?>) {
              return entry;
            }
            return <String, Object?>{
              ...entry,
              'note': entry['note'] ?? '',
              'previous_last_completed_meter':
                  entry['previous_last_completed_meter'] ?? 0,
            };
          })
          .toList(growable: false),
      _ => const <Object?>[],
    };

    return <String, Object?>{
      ...payload,
      'schema_version': 2,
      'items': normalizedItems,
      'logs': normalizedLogs,
      'shopping_checks': payload['shopping_checks'] ?? const <Object?>[],
    };
  }

  Future<void> _reconcileNotificationsSafely(
    List<MaintenanceItem> items, {
    List<AssetIdentity> assets = const <AssetIdentity>[],
  }) async {
    final scheduler = _reminderScheduler;
    if (scheduler == null) {
      return;
    }
    await scheduler.reconcileAll(items, assets: assets);
  }

  MaintenanceItemModel? _parseItemModel(Map<String, Object?> entry) {
    final id = entry['id'];
    final name = entry['name'];
    final category = entry['category'];
    final scope = entry['scope'];
    final triggerType = entry['trigger_type'];
    final intervalValue = entry['interval_value'];
    final unitLabel = entry['unit_label'];
    final lastCompletedAtMs = entry['last_completed_at_ms'];

    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        category is! String ||
        scope is! String ||
        triggerType is! String ||
        intervalValue is! num ||
        intervalValue.toInt() <= 0 ||
        unitLabel is! String ||
        lastCompletedAtMs is! num) {
      return null;
    }

    final assigneeName = entry['assignee_name'];
    if (assigneeName is! String?) return null;
    final lastCompletedMeter = entry['last_completed_meter'];
    if (lastCompletedMeter is! num?) return null;
    final currentMeter = entry['current_meter'];
    if (currentMeter is! num?) return null;
    final techSpecNote = entry['tech_spec_note'];
    if (techSpecNote is! String?) return null;
    final sparePartName = entry['spare_part_name'];
    if (sparePartName is! String?) return null;
    final snoozedUntilMs = entry['snoozed_until_ms'];
    if (snoozedUntilMs is! num?) return null;
    final assetId = entry['asset_id'];
    if (assetId is! String?) return null;

    return MaintenanceItemModel(
      id: id,
      name: name,
      category: category,
      scope: scope,
      assigneeName: assigneeName,
      triggerType: triggerType,
      intervalValue: intervalValue.toInt(),
      unitLabel: unitLabel,
      lastCompletedAtMs: lastCompletedAtMs.toInt(),
      lastCompletedMeter: lastCompletedMeter?.toInt() ?? 0,
      currentMeter: currentMeter?.toInt() ?? 0,
      techSpecNote: techSpecNote ?? '',
      sparePartName: sparePartName,
      snoozedUntilMs: snoozedUntilMs?.toInt(),
      assetId: assetId,
    );
  }

  AssetIdentityModel? _parseAssetModel(Map<String, Object?> entry) {
    final id = entry['id'];
    final name = entry['name'];
    final category = entry['category'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        category is! String) {
      return null;
    }
    final brandModel = entry['brand_model'];
    final storageLocation = entry['storage_location'];
    final photoPath = entry['photo_path'];
    final customSpecsJson = entry['custom_specs_json'];
    final purchaseDateMs = entry['purchase_date_ms'];
    final purchasePrice = entry['purchase_price'];
    final vendorName = entry['vendor_name'];
    final serialNumber = entry['serial_number'];
    final warrantyExpiresAtMs = entry['warranty_expires_at_ms'];
    final receiptPhotoPath = entry['receipt_photo_path'];

    if (brandModel is! String? ||
        storageLocation is! String? ||
        photoPath is! String? ||
        customSpecsJson is! String? ||
        purchaseDateMs is! num? ||
        purchasePrice is! num? ||
        vendorName is! String? ||
        serialNumber is! String? ||
        warrantyExpiresAtMs is! num? ||
        receiptPhotoPath is! String?) {
      return null;
    }

    return AssetIdentityModel(
      id: id,
      name: name,
      category: category,
      brandModel: brandModel ?? '',
      storageLocation: storageLocation ?? '',
      photoPath: photoPath,
      customSpecsJson: customSpecsJson ?? '[]',
      purchaseDateMs: purchaseDateMs?.toInt(),
      purchasePrice: purchasePrice?.toInt(),
      vendorName: vendorName ?? '',
      serialNumber: serialNumber ?? '',
      warrantyExpiresAtMs: warrantyExpiresAtMs?.toInt(),
      receiptPhotoPath: receiptPhotoPath,
    );
  }

  MaintenanceLogModel? _parseLogModel(Map<String, Object?> entry) {
    final id = entry['id'];
    final itemId = entry['item_id'];
    final completedAtMs = entry['completed_at_ms'];
    final prevAtMs = entry['previous_last_completed_at_ms'];

    if (id is! String ||
        id.trim().isEmpty ||
        itemId is! String ||
        completedAtMs is! num ||
        prevAtMs is! num) {
      return null;
    }

    final meterReading = entry['meter_reading'];
    if (meterReading is! num?) return null;
    final note = entry['note'];
    if (note is! String?) return null;
    final prevMeter = entry['previous_last_completed_meter'];
    if (prevMeter is! num?) return null;
    final costAmount = entry['cost_amount'];
    if (costAmount is! num?) return null;
    final dueAtCompletionMs = entry['due_at_completion_ms'];
    if (dueAtCompletionMs is! num?) return null;
    final wasSnoozed = entry['was_snoozed'];
    if (wasSnoozed is! num?) return null;

    return MaintenanceLogModel(
      id: id,
      itemId: itemId,
      completedAtMs: completedAtMs.toInt(),
      meterReading: meterReading?.toInt(),
      note: note ?? '',
      previousLastCompletedAtMs: prevAtMs.toInt(),
      previousLastCompletedMeter: prevMeter?.toInt() ?? 0,
      costAmount: costAmount?.toInt(),
      dueAtCompletionMs: dueAtCompletionMs?.toInt(),
      wasSnoozed: wasSnoozed?.toInt() ?? 0,
    );
  }
}

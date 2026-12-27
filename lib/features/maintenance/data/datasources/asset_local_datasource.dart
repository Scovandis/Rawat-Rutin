import 'package:drift/drift.dart';
import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/database/models/asset_identity_model.dart';

class AssetLocalDataSource {
  const AssetLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<AssetIdentityModel>> fetchAllAssets() async {
    final rows = await _db
        .customSelect('SELECT * FROM assets ORDER BY name COLLATE NOCASE ASC')
        .get();
    return rows
        .map((QueryRow row) => AssetIdentityModel.fromMap(row.data))
        .toList(growable: false);
  }

  Future<AssetIdentityModel?> fetchAssetById(String id) async {
    final rows = await _db.customSelect(
      'SELECT * FROM assets WHERE id = ? LIMIT 1',
      variables: <Variable<Object>>[Variable.withString(id)],
    ).get();
    if (rows.isEmpty) {
      return null;
    }
    return AssetIdentityModel.fromMap(rows.first.data);
  }

  Future<void> upsertAsset(AssetIdentityModel model) async {
    await _db.customStatement(
      '''
      INSERT INTO assets (
        id, name, category, brand_model, storage_location, photo_path,
        custom_specs_json, purchase_date_ms, purchase_price, vendor_name,
        serial_number, warranty_expires_at_ms, receipt_photo_path
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        name = excluded.name,
        category = excluded.category,
        brand_model = excluded.brand_model,
        storage_location = excluded.storage_location,
        photo_path = excluded.photo_path,
        custom_specs_json = excluded.custom_specs_json,
        purchase_date_ms = excluded.purchase_date_ms,
        purchase_price = excluded.purchase_price,
        vendor_name = excluded.vendor_name,
        serial_number = excluded.serial_number,
        warranty_expires_at_ms = excluded.warranty_expires_at_ms,
        receipt_photo_path = excluded.receipt_photo_path
      ''',
      <Object?>[
        model.id,
        model.name,
        model.category,
        model.brandModel,
        model.storageLocation,
        model.photoPath,
        model.customSpecsJson,
        model.purchaseDateMs,
        model.purchasePrice,
        model.vendorName,
        model.serialNumber,
        model.warrantyExpiresAtMs,
        model.receiptPhotoPath,
      ],
    );
  }

  Future<void> deleteAsset(String id) async {
    await _db.transaction(() async {
      await _db.customStatement(
        'UPDATE maintenance_items SET asset_id = NULL WHERE asset_id = ?',
        <Object?>[id],
      );
      await _db.customStatement(
        'DELETE FROM assets WHERE id = ?',
        <Object?>[id],
      );
    });
  }
}

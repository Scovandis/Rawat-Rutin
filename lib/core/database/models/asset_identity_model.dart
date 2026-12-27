import 'dart:convert';

import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class AssetIdentityModel {
  const AssetIdentityModel({
    required this.id,
    required this.name,
    required this.category,
    this.brandModel = '',
    this.storageLocation = '',
    this.photoPath,
    this.customSpecsJson = '[]',
    this.purchaseDateMs,
    this.purchasePrice,
    this.vendorName = '',
    this.serialNumber = '',
    this.warrantyExpiresAtMs,
    this.receiptPhotoPath,
  });

  factory AssetIdentityModel.fromEntity(AssetIdentity entity) {
    final specsJson = jsonEncode(
      entity.customSpecs.map((e) => e.toJson()).toList(growable: false),
    );
    return AssetIdentityModel(
      id: entity.id,
      name: entity.name,
      category: entity.category.name,
      brandModel: entity.brandModel,
      storageLocation: entity.storageLocation,
      photoPath: entity.photoPath,
      customSpecsJson: specsJson,
      purchaseDateMs: entity.purchaseDate?.millisecondsSinceEpoch,
      purchasePrice: entity.purchasePrice,
      vendorName: entity.vendorName,
      serialNumber: entity.serialNumber,
      warrantyExpiresAtMs: entity.warrantyExpiresAt?.millisecondsSinceEpoch,
      receiptPhotoPath: entity.receiptPhotoPath,
    );
  }

  factory AssetIdentityModel.fromMap(Map<String, Object?> map) {
    return AssetIdentityModel(
      id: map['id']! as String,
      name: map['name']! as String,
      category: map['category']! as String,
      brandModel: (map['brand_model'] as String?) ?? '',
      storageLocation: (map['storage_location'] as String?) ?? '',
      photoPath: map['photo_path'] as String?,
      customSpecsJson: (map['custom_specs_json'] as String?) ?? '[]',
      purchaseDateMs: (map['purchase_date_ms'] as num?)?.toInt(),
      purchasePrice: (map['purchase_price'] as num?)?.toInt(),
      vendorName: (map['vendor_name'] as String?) ?? '',
      serialNumber: (map['serial_number'] as String?) ?? '',
      warrantyExpiresAtMs: (map['warranty_expires_at_ms'] as num?)?.toInt(),
      receiptPhotoPath: map['receipt_photo_path'] as String?,
    );
  }

  final String id;
  final String name;
  final String category;
  final String brandModel;
  final String storageLocation;
  final String? photoPath;
  final String customSpecsJson;
  final int? purchaseDateMs;
  final int? purchasePrice;
  final String vendorName;
  final String serialNumber;
  final int? warrantyExpiresAtMs;
  final String? receiptPhotoPath;

  AssetIdentity toEntity() {
    final parsedCategory = MaintenanceCategory.values.firstWhere(
      (c) => c.name == category,
      orElse: () => MaintenanceCategory.homeElectronics,
    );
    final specs = <AssetSpecEntry>[];
    try {
      final decoded = jsonDecode(customSpecsJson);
      if (decoded is List<Object?>) {
        for (final raw in decoded) {
          final parsed = AssetSpecEntry.fromJson(raw);
          if (parsed != null) {
            specs.add(parsed);
          }
        }
      }
    } on FormatException {
      // Abaikan JSON specs yang korup alih-alih melempar error ke UI.
    }

    return AssetIdentity(
      id: id,
      name: name,
      category: parsedCategory,
      brandModel: brandModel,
      storageLocation: storageLocation,
      photoPath: photoPath,
      customSpecs: List<AssetSpecEntry>.unmodifiable(specs),
      purchaseDate: purchaseDateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(purchaseDateMs!)
          : null,
      purchasePrice: purchasePrice,
      vendorName: vendorName,
      serialNumber: serialNumber,
      warrantyExpiresAt: warrantyExpiresAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(warrantyExpiresAtMs!)
          : null,
      receiptPhotoPath: receiptPhotoPath,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'category': category,
      'brand_model': brandModel,
      'storage_location': storageLocation,
      'photo_path': photoPath,
      'custom_specs_json': customSpecsJson,
      'purchase_date_ms': purchaseDateMs,
      'purchase_price': purchasePrice,
      'vendor_name': vendorName,
      'serial_number': serialNumber,
      'warranty_expires_at_ms': warrantyExpiresAtMs,
      'receipt_photo_path': receiptPhotoPath,
    };
  }
}

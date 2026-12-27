import 'package:equatable/equatable.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class AssetSpecEntry extends Equatable {
  const AssetSpecEntry({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  Map<String, Object?> toJson() => <String, Object?>{
        'label': label,
        'value': value,
      };

  static AssetSpecEntry? fromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      return null;
    }
    final label = raw['label']?.toString().trim() ?? '';
    final value = raw['value']?.toString().trim() ?? '';
    if (label.isEmpty && value.isEmpty) {
      return null;
    }
    return AssetSpecEntry(label: label, value: value);
  }

  @override
  List<Object?> get props => [label, value];
}

class AssetIdentity extends Equatable {
  const AssetIdentity({
    required this.id,
    required this.name,
    required this.category,
    this.brandModel = '',
    this.storageLocation = '',
    this.photoPath,
    this.customSpecs = const <AssetSpecEntry>[],
    this.purchaseDate,
    this.purchasePrice,
    this.vendorName = '',
    this.serialNumber = '',
    this.warrantyExpiresAt,
    this.receiptPhotoPath,
  });

  final String id;
  final String name;
  final MaintenanceCategory category;
  final String brandModel;
  final String storageLocation;
  final String? photoPath;
  final List<AssetSpecEntry> customSpecs;
  final DateTime? purchaseDate;
  final int? purchasePrice;
  final String vendorName;
  final String serialNumber;
  final DateTime? warrantyExpiresAt;
  final String? receiptPhotoPath;

  /// Sisa hari hingga tanggal habis garansi. Negatif bila garansi sudah lewat.
  int? warrantyRemainingDays(DateTime now) {
    final expiry = warrantyExpiresAt;
    if (expiry == null) {
      return null;
    }
    final today = DateTime(now.year, now.month, now.day);
    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    return expiryDay.difference(today).inDays;
  }

  bool isWarrantyExpiringSoon(DateTime now, {int thresholdDays = 30}) {
    final remaining = warrantyRemainingDays(now);
    if (remaining == null) {
      return false;
    }
    return remaining >= 0 && remaining <= thresholdDays;
  }

  String formatShareableSpecs({
    required String categoryLabel,
    required String brandLabel,
    required String locationLabel,
    required String serialLabel,
    required String warrantyLabel,
    String? formattedWarrantyDate,
  }) {
    final buffer = StringBuffer()
      ..writeln('*$name* ($categoryLabel)');
    if (brandModel.trim().isNotEmpty) {
      buffer.writeln('- $brandLabel: ${brandModel.trim()}');
    }
    if (storageLocation.trim().isNotEmpty) {
      buffer.writeln('- $locationLabel: ${storageLocation.trim()}');
    }
    if (serialNumber.trim().isNotEmpty) {
      buffer.writeln('- $serialLabel: ${serialNumber.trim()}');
    }
    for (final spec in customSpecs) {
      if (spec.label.trim().isNotEmpty || spec.value.trim().isNotEmpty) {
        buffer.writeln('- ${spec.label.trim()}: ${spec.value.trim()}');
      }
    }
    if (formattedWarrantyDate != null && formattedWarrantyDate.isNotEmpty) {
      buffer.writeln('- $warrantyLabel: $formattedWarrantyDate');
    }
    return buffer.toString().trimRight();
  }

  AssetIdentity copyWith({
    String? id,
    String? name,
    MaintenanceCategory? category,
    String? brandModel,
    String? storageLocation,
    String? photoPath,
    bool clearPhoto = false,
    List<AssetSpecEntry>? customSpecs,
    DateTime? purchaseDate,
    bool clearPurchaseDate = false,
    int? purchasePrice,
    bool clearPurchasePrice = false,
    String? vendorName,
    String? serialNumber,
    DateTime? warrantyExpiresAt,
    bool clearWarrantyDate = false,
    String? receiptPhotoPath,
    bool clearReceiptPhoto = false,
  }) {
    return AssetIdentity(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      brandModel: brandModel ?? this.brandModel,
      storageLocation: storageLocation ?? this.storageLocation,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      customSpecs: customSpecs ?? this.customSpecs,
      purchaseDate:
          clearPurchaseDate ? null : (purchaseDate ?? this.purchaseDate),
      purchasePrice:
          clearPurchasePrice ? null : (purchasePrice ?? this.purchasePrice),
      vendorName: vendorName ?? this.vendorName,
      serialNumber: serialNumber ?? this.serialNumber,
      warrantyExpiresAt: clearWarrantyDate
          ? null
          : (warrantyExpiresAt ?? this.warrantyExpiresAt),
      receiptPhotoPath: clearReceiptPhoto
          ? null
          : (receiptPhotoPath ?? this.receiptPhotoPath),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        brandModel,
        storageLocation,
        photoPath,
        customSpecs,
        purchaseDate,
        purchasePrice,
        vendorName,
        serialNumber,
        warrantyExpiresAt,
        receiptPhotoPath,
      ];
}

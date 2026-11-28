import 'package:equatable/equatable.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';

class ShoppingEntry extends Equatable {
  const ShoppingEntry({
    required this.itemId,
    required this.itemName,
    required this.sparePartName,
    required this.triggerType,
    required this.remainingUnits,
    required this.unitLabel,
    required this.techSpecHint,
    required this.healthRatio,
    this.isPurchased = false,
  });

  final String itemId;
  final String itemName;
  final String sparePartName;
  final TriggerType triggerType;
  final int remainingUnits;
  final String unitLabel;
  final String techSpecHint;
  final double healthRatio;
  final bool isPurchased;

  ShoppingEntry copyWith({bool? isPurchased}) {
    return ShoppingEntry(
      itemId: itemId,
      itemName: itemName,
      sparePartName: sparePartName,
      triggerType: triggerType,
      remainingUnits: remainingUnits,
      unitLabel: unitLabel,
      techSpecHint: techSpecHint,
      healthRatio: healthRatio,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }

  @override
  List<Object?> get props => [
        itemId,
        itemName,
        sparePartName,
        triggerType,
        remainingUnits,
        unitLabel,
        techSpecHint,
        healthRatio,
        isPurchased,
      ];
}

abstract interface class ShoppingRepository {
  Future<Result<Set<String>>> getPurchasedItemIds();
  Future<Result<void>> togglePurchased({
    required String itemId,
    required bool isPurchased,
  });
}

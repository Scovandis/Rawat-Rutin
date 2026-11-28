import 'package:equatable/equatable.dart';
import 'package:rawat/core/error/result.dart';

class ShoppingEntry extends Equatable {
  const ShoppingEntry({
    required this.itemId,
    required this.itemName,
    required this.sparePartName,
    required this.urgencyLabel,
    required this.techSpecHint,
    required this.healthRatio,
    this.isPurchased = false,
  });

  final String itemId;
  final String itemName;
  final String sparePartName;
  final String urgencyLabel;
  final String techSpecHint;
  final double healthRatio;
  final bool isPurchased;

  ShoppingEntry copyWith({bool? isPurchased}) {
    return ShoppingEntry(
      itemId: itemId,
      itemName: itemName,
      sparePartName: sparePartName,
      urgencyLabel: urgencyLabel,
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
        urgencyLabel,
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

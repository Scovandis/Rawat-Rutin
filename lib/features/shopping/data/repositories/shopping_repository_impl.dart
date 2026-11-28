import 'package:rawat/core/database/app_database.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/shopping/domain/entities/shopping_entry.dart';

class ShoppingRepositoryImpl implements ShoppingRepository {
  const ShoppingRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Result<Set<String>>> getPurchasedItemIds() async {
    try {
      final rows = await _db
          .customSelect(
            'SELECT item_id FROM shopping_checks WHERE is_purchased = 1',
          )
          .get();
      final ids = rows
          .map((r) => r.data['item_id']! as String)
          .toSet();
      return Success(ids);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat status daftar belanja.',
          cause: e,
          code: FailureCode.shoppingLoad,
        ),
      );
    }
  }

  @override
  Future<Result<void>> togglePurchased({
    required String itemId,
    required bool isPurchased,
  }) async {
    try {
      await _db.customStatement(
        '''
        INSERT INTO shopping_checks (item_id, is_purchased)
        VALUES (?, ?)
        ON CONFLICT(item_id) DO UPDATE SET is_purchased = excluded.is_purchased
        ''',
        <Object?>[itemId, isPurchased ? 1 : 0],
      );
      return const Success(null);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memperbarui status belanja.',
          cause: e,
          code: FailureCode.shoppingToggle,
        ),
      );
    }
  }
}

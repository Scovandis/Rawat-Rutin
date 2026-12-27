import 'package:rawat/core/database/models/asset_identity_model.dart';
import 'package:rawat/core/error/failures.dart';
import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/data/datasources/asset_local_datasource.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/repositories/asset_repository.dart';

class AssetRepositoryImpl implements AssetRepository {
  const AssetRepositoryImpl(this._localDataSource);

  final AssetLocalDataSource _localDataSource;

  @override
  Future<Result<List<AssetIdentity>>> getAllAssets() async {
    try {
      final models = await _localDataSource.fetchAllAssets();
      return Success(
        models.map((m) => m.toEntity()).toList(growable: false),
      );
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat daftar aset.',
          cause: e,
          code: FailureCode.databaseLoadItems,
        ),
      );
    }
  }

  @override
  Future<Result<AssetIdentity>> getAssetById(String id) async {
    try {
      final model = await _localDataSource.fetchAssetById(id);
      if (model == null) {
        return const Error(
          DatabaseFailure(
            'Aset tidak ditemukan.',
            code: FailureCode.itemNotFound,
          ),
        );
      }
      return Success(model.toEntity());
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal memuat detail aset.',
          cause: e,
          code: FailureCode.databaseLoadDetail,
        ),
      );
    }
  }

  @override
  Future<Result<AssetIdentity>> saveAsset(AssetIdentity asset) async {
    try {
      await _localDataSource.upsertAsset(AssetIdentityModel.fromEntity(asset));
      return Success(asset);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menyimpan identitas aset.',
          cause: e,
          code: FailureCode.databaseSaveItem,
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteAsset(String id) async {
    try {
      await _localDataSource.deleteAsset(id);
      return const Success(null);
    } on Object catch (e) {
      return Error(
        DatabaseFailure(
          'Gagal menghapus aset.',
          cause: e,
          code: FailureCode.databaseDeleteItem,
        ),
      );
    }
  }
}

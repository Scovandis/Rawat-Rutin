import 'package:rawat/core/error/result.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';

abstract interface class AssetRepository {
  Future<Result<List<AssetIdentity>>> getAllAssets();

  Future<Result<AssetIdentity>> getAssetById(String id);

  Future<Result<AssetIdentity>> saveAsset(AssetIdentity asset);

  Future<Result<void>> deleteAsset(String id);
}

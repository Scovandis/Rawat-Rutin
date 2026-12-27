import 'package:equatable/equatable.dart';
import 'package:rawat/core/error/result.dart';

enum RestoreConflictMode { overwrite, merge }

class BackupSummary extends Equatable {
  const BackupSummary({
    required this.exportedAt,
    required this.itemCount,
    required this.logCount,
    this.assetCount = 0,
  });

  final DateTime exportedAt;
  final int itemCount;
  final int logCount;
  final int assetCount;

  @override
  List<Object?> get props => [exportedAt, itemCount, logCount, assetCount];
}

abstract interface class BackupRepository {
  Future<Result<(String jsonPayload, BackupSummary summary)>> exportBackupJson(
    DateTime now,
  );

  Future<Result<BackupSummary>> importBackupJson(
    String jsonPayload, {
    RestoreConflictMode mode = RestoreConflictMode.overwrite,
  });
}

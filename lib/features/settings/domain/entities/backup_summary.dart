import 'package:equatable/equatable.dart';
import 'package:rawat/core/error/result.dart';

class BackupSummary extends Equatable {
  const BackupSummary({
    required this.exportedAt,
    required this.itemCount,
    required this.logCount,
  });

  final DateTime exportedAt;
  final int itemCount;
  final int logCount;

  @override
  List<Object?> get props => [exportedAt, itemCount, logCount];
}

abstract interface class BackupRepository {
  Future<Result<(String jsonPayload, BackupSummary summary)>> exportBackupJson(
    DateTime now,
  );

  Future<Result<BackupSummary>> importBackupJson(String jsonPayload);
}

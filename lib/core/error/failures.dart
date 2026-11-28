enum FailureCode {
  databaseLoadItems,
  itemNotFound,
  databaseLoadDetail,
  databaseLoadLogs,
  databaseSaveItem,
  databaseDeleteItem,
  databaseComplete,
  databaseUndo,
  databaseUpdateNote,
  databaseUpdateMeter,
  databaseSnooze,
  logNotFound,
  shoppingLoad,
  shoppingToggle,
  validMeterBelowLast,
  validNameRequired,
  validIntervalPositive,
  validCurrentMeterBelowLast,
  validSnoozeRange,
  backupExport,
  backupEmpty,
  backupTooLarge,
  backupInvalidObject,
  backupWrongApp,
  backupUnsupportedSchema,
  backupInvalidEntry,
  backupCorruptColumns,
  backupMalformedJson,
  backupRestoreFailed,
}

sealed class Failure {
  const Failure(
    this.message, {
    this.cause,
    this.code,
    this.params = const <String, String>{},
  });

  final String message;
  final Object? cause;
  final FailureCode? code;
  final Map<String, String> params;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(
    super.message, {
    super.cause,
    super.code,
    super.params,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.cause,
    super.code,
    super.params,
  });
}

final class BackupFailure extends Failure {
  const BackupFailure(
    super.message, {
    super.cause,
    super.code,
    super.params,
  });
}

final class NotificationFailure extends Failure {
  const NotificationFailure(
    super.message, {
    super.cause,
    super.code,
    super.params,
  });
}

/// Wrapper pengecualian ringan agar provider asinkron tetap membawa kode [Failure] ke UI.
class FailureException implements Exception {
  const FailureException(this.failure);

  final Failure failure;

  @override
  String toString() => failure.message;
}

sealed class Failure {
  const Failure(this.message, {this.cause});

  final String message;
  final Object? cause;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.cause});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.cause});
}

final class BackupFailure extends Failure {
  const BackupFailure(super.message, {super.cause});
}

final class NotificationFailure extends Failure {
  const NotificationFailure(super.message, {super.cause});
}

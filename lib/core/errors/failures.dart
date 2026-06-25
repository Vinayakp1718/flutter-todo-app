/// Domain-level failure representation for user-facing errors.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to access local storage.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Item not found.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class NotificationFailure extends Failure {
  const NotificationFailure([super.message = 'Failed to schedule notification.']);
}

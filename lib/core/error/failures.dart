/// Describes an expected application failure.
abstract class Failure {
  final String message;

  const Failure(this.message);
}

/// Describes a failure returned by a remote server.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'A server error occurred.']);
}

/// Describes a failure caused by unavailable connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'A network connection error occurred.',
  ]);
}

/// Describes a request timeout failure.
class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The request timed out.']);
}

/// Describes a failure reading or writing cached data.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'A cache error occurred.']);
}

/// Describes invalid input or business data.
class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'The provided data is invalid.']);
}

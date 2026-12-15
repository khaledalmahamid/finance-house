/// Represents an error returned by a remote server.
class ServerException implements Exception {
  final String message;

  const ServerException([this.message = 'A server error occurred.']);
}

/// Represents a network connection failure.
class NetworkException implements Exception {
  final String message;

  const NetworkException([
    this.message = 'A network connection error occurred.',
  ]);
}

/// Represents a request that exceeded its time limit.
class TimeoutException implements Exception {
  final String message;

  const TimeoutException([this.message = 'The request timed out.']);
}

/// Represents invalid or unavailable local cache data.
class CacheException implements Exception {
  final String message;

  const CacheException([this.message = 'A cache error occurred.']);
}

/// Represents a rejected server certificate.
class CertificateException implements Exception {
  final String message;

  const CertificateException([
    this.message = 'The server certificate is invalid.',
  ]);
}

/// Represents a request cancelled before completion.
class RequestCancelledException implements Exception {
  final String message;

  const RequestCancelledException([
    this.message = 'The request was cancelled.',
  ]);
}

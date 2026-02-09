/// Data-layer exceptions. Repositories catch these and map to [Failure].
/// Separates "what went wrong at the source" from "what the app reports".
class ServerException implements Exception {
  const ServerException([this.message]);
  final String? message;
}

class CacheException implements Exception {
  const CacheException([this.message]);
  final String? message;
}

class NetworkException implements Exception {
  const NetworkException([this.message]);
  final String? message;
}

class UnauthorizedException implements Exception {
  const UnauthorizedException([this.message]);
  final String? message;
}

class TimeoutException implements Exception {
  const TimeoutException([this.message]);
  final String? message;
}

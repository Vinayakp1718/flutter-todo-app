/// Data-layer exceptions thrown before mapping to [Failure].
class CacheException implements Exception {
  const CacheException([this.message = 'Cache error']);
  final String message;

  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  const NotFoundException([this.message = 'Not found']);
  final String message;

  @override
  String toString() => message;
}

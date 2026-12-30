enum ApiErrorKind {
  missingKey,
  auth,
  invalidRequest,
  notFound,
  notRunning,
  rateLimited,
  server,
  network,
  badResponse,
}

class ApiException implements Exception {
  const ApiException(this.kind, this.message,
      {this.code, this.traceId, this.details});

  final ApiErrorKind kind;
  final String message;
  final String? code;
  final String? traceId;
  final Map<String, dynamic>? details;

  /// Old data is still useful for temporary failures only.
  bool get allowsStale =>
      kind == ApiErrorKind.network ||
      kind == ApiErrorKind.server ||
      kind == ApiErrorKind.rateLimited ||
      kind == ApiErrorKind.badResponse;

  @override
  String toString() => 'ApiException(${kind.name}, $code): $message';
}

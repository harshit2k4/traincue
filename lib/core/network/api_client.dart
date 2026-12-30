import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../error/api_exception.dart';
import '../quota/quota_tracker.dart';
import '../security/api_key_store.dart';

class ApiClient {
  ApiClient({required this.keys, required this.quota, Dio? dio, this.backoff = const Duration(seconds: 1)})
      : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = ApiConfig.baseUrl
      ..connectTimeout = ApiConfig.connectTimeout
      ..receiveTimeout = ApiConfig.receiveTimeout;
  }

  final ApiKeyStore keys;
  final QuotaTracker quota;
  final Duration backoff;
  final Dio _dio;

  /// Returns the `data` part of the response envelope.
  Future<Object?> get(String path, [Map<String, dynamic>? query]) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Object?> _send(String method, String path,
      {Map<String, dynamic>? query, Object? body}) async {
    final key = await keys.read();
    if (key == null || key.isEmpty) {
      throw const ApiException(ApiErrorKind.missingKey, 'Add your API key in Settings.');
    }
    if (quota.isExhausted) {
      throw const ApiException(ApiErrorKind.rateLimited, 'Monthly quota used up.');
    }

    for (var attempt = 0;; attempt++) {
      try {
        final res = await _dio.request<Object?>(
          path,
          queryParameters: query,
          data: body,
          options: Options(method: method, headers: {'Authorization': 'Bearer $key'}),
        );
        _readQuota(res.headers);
        final json = res.data;
        if (json is Map && json['success'] == true) return json['data'];
        throw const ApiException(ApiErrorKind.badResponse, 'Unexpected response.');
      } on DioException catch (e) {
        final res = e.response;
        if (res != null) _readQuota(res.headers);
        final error = _map(e);
        final retryable = (res?.statusCode == 500 || res?.statusCode == 503) &&
            error.code != 'DB_SCHEMA_ERROR';
        if (!retryable || attempt >= ApiConfig.maxRetries) throw error;
        await Future<void>.delayed(backoff * (1 << attempt));
      }
    }
  }

  void _readQuota(Headers h) => quota.update(
        remaining: h.value('x-ratelimit-remaining-month'),
        limit: h.value('x-ratelimit-limit-month'),
      );

  ApiException _map(DioException e) {
    final status = e.response?.statusCode;
    if (status == null) {
      return const ApiException(ApiErrorKind.network, 'Cannot reach the server.');
    }
    final body = e.response?.data;
    final error = body is Map ? body['error'] : null;
    final meta = body is Map ? body['meta'] : null;
    final code = error is Map ? error['code']?.toString() : null;
    final message = error is Map ? error['message']?.toString() : null;
    final details = error is Map ? error['details'] : null;

    final kind = switch (status) {
      400 => ApiErrorKind.invalidRequest,
      401 => ApiErrorKind.auth,
      403 => code == 'HISTORICAL_NOT_INCLUDED' ? ApiErrorKind.invalidRequest : ApiErrorKind.auth,
      404 => ApiErrorKind.notFound,
      422 => ApiErrorKind.notRunning,
      429 => ApiErrorKind.rateLimited,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.badResponse,
    };

    return ApiException(
      kind,
      message ?? 'Request failed ($status).',
      code: code,
      traceId: meta is Map ? meta['traceId']?.toString() : null,
      details: details is Map ? Map<String, dynamic>.from(details) : null,
    );
  }
}

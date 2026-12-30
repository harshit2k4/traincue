abstract final class ApiConfig {
  static const baseUrl = 'https://api.railradar.in';
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 20);

  /// Every attempt counts against the quota, so keep this small.
  static const maxRetries = 2;
}

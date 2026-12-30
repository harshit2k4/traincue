import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class ApiKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> clear();
}

class SecureApiKeyStore implements ApiKeyStore {
  SecureApiKeyStore([this._storage = const FlutterSecureStorage()]);

  static const _name = 'railradar_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) =>
      _storage.write(key: _name, value: key.trim());

  @override
  Future<void> clear() => _storage.delete(key: _name);
}

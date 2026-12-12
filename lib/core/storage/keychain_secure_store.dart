import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_store.dart';

class KeychainSecureStore implements SecureStore {
  KeychainSecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> writeToken(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  @override
  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}

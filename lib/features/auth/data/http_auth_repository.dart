import '../../../core/api/api_client.dart';
import '../../../core/api/json_guard.dart';
import '../../../core/api/json_read.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<void> signIn(String username, String password) async {
    final body = await _api.post(
      '/auth/login',
      {'username': username, 'password': password},
      expected: const {200},
    );
    final token = parseJson(
      'login',
      () => jsonObject(body, 'login').readString('accessToken'),
    );
    await _store.writeToken(token);
  }

  @override
  Future<void> signOut() => _store.deleteToken();
}

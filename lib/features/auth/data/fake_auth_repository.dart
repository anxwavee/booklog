import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store);

  final SecureStore _store;

  @override
  Future<void> signIn(String username, String password) async {
    if (password == 'wrong') throw const ClientErrorException(400);
    await _store.writeToken('fake-token-for-$username');
  }

  @override
  Future<void> signOut() => _store.deleteToken();
}

import 'package:flutter_test/flutter_test.dart';
import 'package:booklog/core/api/api_exception.dart';
import 'package:booklog/core/storage/memory_secure_store.dart';
import 'package:booklog/features/auth/state/auth_controller.dart';
import 'package:booklog/features/auth/data/fake_auth_repository.dart';

void main() {
  test('sign in stores a token; sign out deletes it', () async {
    final store = MemorySecureStore();
    final controller = AuthController(FakeAuthRepository(store));

    expect(await controller.signIn('emilys', 'secret'), isTrue);
    expect(await store.readToken(), isNotNull);

    await controller.signOut();
    expect(await store.readToken(), isNull);
  });

  test('a wrong password becomes an error and no token', () async {
    final store = MemorySecureStore();
    final controller = AuthController(FakeAuthRepository(store));

    expect(await controller.signIn('emilys', 'wrong'), isFalse);
    expect(controller.error, isA<ClientErrorException>());
    expect(await store.readToken(), isNull);
  });
}

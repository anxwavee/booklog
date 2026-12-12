import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/app/book_log_app.dart';
import 'core/env.dart';
import 'core/storage/file_json_cache.dart';
import 'core/storage/keychain_secure_store.dart';
import 'core/storage/memory_secure_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/books/data/book_repository.dart';
import 'features/books/state/book_search_controller.dart';
import 'features/books/data/fake_book_repository.dart';
import 'features/books/data/http_book_repository.dart';
import 'features/diary/state/diary_controller.dart';
import 'features/diary/data/diary_repository.dart';
import 'features/diary/data/fake_diary_repository.dart';
import 'features/diary/data/http_diary_repository.dart';
import 'features/settings/data/profile_photo_picker.dart';
import 'features/settings/state/settings_controller.dart';

typedef Repositories = ({
  BookRepository books,
  DiaryRepository diary,
  AuthRepository auth,
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs);
  final SecureStore secureStore = Env.useFakes
      ? MemorySecureStore()
      : KeychainSecureStore();
  final signedIn = await secureStore.readToken() != null;
  final repositories = Env.useFakes
      ? _fakeRepositories(secureStore)
      : _httpRepositories(secureStore);

  runApp(
    MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: repositories.books),
        Provider<ProfilePhotoPicker>(create: (_) => ProfilePhotoPicker()),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthController(repositories.auth),
        ),
        ChangeNotifierProvider(
          create: (_) => BookSearchController(repositories.books),
        ),
        ChangeNotifierProvider(
          create: (_) => DiaryController(
            repositories.diary,
            initialFilter: settings.defaultFilter,
          )..load(),
        ),
      ],
      child: BookLogApp(signedIn: signedIn),
    ),
  );
}

Repositories _httpRepositories(SecureStore secureStore) {
  final client = createHttpClient();
  return (
    books: HttpBookRepository(
      ApiClient(client, host: Env.catalogueHost),
      FileJsonCache(),
    ),
    diary: HttpDiaryRepository(
      ApiClient(
        client,
        host: Env.collectionHost,
        basePath: Env.collectionPath,
        secureStore: secureStore,
      ),
    ),
    auth: HttpAuthRepository(
      ApiClient(client, host: Env.authHost),
      secureStore,
    ),
  );
}

Repositories _fakeRepositories(SecureStore secureStore) {
  const delay = Duration(milliseconds: 400);
  return (
    books: FakeBookRepository(delay: delay),
    diary: FakeDiaryRepository(seed: FakeDiaryRepository.sample, delay: delay),
    auth: FakeAuthRepository(secureStore),
  );
}

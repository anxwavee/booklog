class Env {
  const Env._();

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  static const String collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: 'example.mockapi.io',
  );

  static const String collectionPath = String.fromEnvironment(
    'COLLECTION_PATH',
    defaultValue: '/api/v1',
  );

  static const String authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}

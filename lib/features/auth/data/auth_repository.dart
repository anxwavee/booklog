abstract interface class AuthRepository {
  Future<void> signIn(String username, String password);

  Future<void> signOut();
}

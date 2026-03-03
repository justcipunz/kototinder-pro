abstract class AuthRepository {
  Future<bool> isLoggedIn();
  Future<bool> isRegistered();
  Future<String?> getCurrentUserEmail();

  Future<void> signUp({
    required String email,
    required String password,
  });

  Future<bool> login({
    required String email,
    required String password,
  });

  Future<void> logout();
}
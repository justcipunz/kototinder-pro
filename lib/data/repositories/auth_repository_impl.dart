import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<bool> isLoggedIn() {
    return localDataSource.isLoggedIn();
  }

  @override
  Future<bool> isRegistered() {
    return localDataSource.isRegistered();
  }

  @override
  Future<String?> getCurrentUserEmail() {
    return localDataSource.getCurrentUserEmail();
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final alreadyExists =
        await localDataSource.isEmailAlreadyRegistered(normalizedEmail);

    if (alreadyExists) {
      throw Exception('Аккаунт с таким email уже существует');
    }

    await localDataSource.saveCredentials(
      email: normalizedEmail,
      password: password,
    );

    await localDataSource.setCurrentUserEmail(normalizedEmail);
  }

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final isValid = await localDataSource.validateCredentials(
      email: normalizedEmail,
      password: password,
    );

    if (isValid) {
      await localDataSource.setCurrentUserEmail(normalizedEmail);
      return true;
    }

    return false;
  }

  @override
  Future<void> logout() {
    return localDataSource.logout();
  }
}
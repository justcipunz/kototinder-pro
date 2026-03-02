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
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final alreadyRegistered = await localDataSource.isRegistered();

    if (alreadyRegistered) {
      throw Exception('Аккаунт уже зарегистрирован на этом устройстве');
    }

    await localDataSource.saveCredentials(
      email: email,
      password: password,
    );
    await localDataSource.setLoggedIn(true);
  }

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final isValid = await localDataSource.validateCredentials(
      email: email,
      password: password,
    );

    if (isValid) {
      await localDataSource.setLoggedIn(true);
      return true;
    }

    return false;
  }

  @override
  Future<void> logout() {
    return localDataSource.logout();
  }
}
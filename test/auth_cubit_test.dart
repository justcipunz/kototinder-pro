import 'package:flutter_test/flutter_test.dart';
import 'package:kototinder/domain/repositories/auth_repository.dart';
import 'package:kototinder/presentation/cubits/auth_cubit.dart';
import 'package:kototinder/presentation/cubits/auth_state.dart';

class FakeAuthRepository implements AuthRepository {
  final Map<String, String> _users = {};
  String? _currentUserEmail;

  @override
  Future<String?> getCurrentUserEmail() async => _currentUserEmail;

  @override
  Future<bool> isLoggedIn() async => (_currentUserEmail ?? '').isNotEmpty;

  @override
  Future<bool> isRegistered() async => _users.isNotEmpty;

  @override
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_users[normalizedEmail] == password) {
      _currentUserEmail = normalizedEmail;
      return true;
    }

    return false;
  }

  @override
  Future<void> logout() async {
    _currentUserEmail = null;
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_users.containsKey(normalizedEmail)) {
      throw Exception('Аккаунт с таким email уже существует');
    }

    _users[normalizedEmail] = password;
    _currentUserEmail = normalizedEmail;
  }
}

void main() {
  group('AuthCubit', () {
    test('signUp authenticates user and stores current email', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository: repository);

      final success = await cubit.signUp(
        email: 'test@mail.com',
        password: '123456',
      );

      expect(success, true);
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.currentUserEmail, 'test@mail.com');
      expect(cubit.state.isRegistered, true);
      expect(cubit.state.errorMessage, isNull);
    });

    test('login with wrong password returns unauthenticated and error', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository: repository);

      await cubit.signUp(
        email: 'test@mail.com',
        password: '123456',
      );
      await cubit.logout();

      final success = await cubit.login(
        email: 'test@mail.com',
        password: 'wrong_password',
      );

      expect(success, false);
      expect(cubit.state.status, AuthStatus.unauthenticated);
      expect(cubit.state.errorMessage, 'Неверный email или пароль');
    });

    test('logout clears current user and makes state unauthenticated', () async {
      final repository = FakeAuthRepository();
      final cubit = AuthCubit(repository: repository);

      await cubit.signUp(
        email: 'test@mail.com',
        password: '123456',
      );
      await cubit.logout();

      expect(cubit.state.status, AuthStatus.unauthenticated);
      expect(cubit.state.currentUserEmail, isNull);
    });
  });
}
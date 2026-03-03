import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kototinder/domain/repositories/auth_repository.dart';
import 'package:kototinder/presentation/cubits/auth_cubit.dart';
import 'package:kototinder/presentation/screens/login_screen.dart';

class FakeAuthRepository implements AuthRepository {
  final Map<String, String> _users = {
    'user@mail.com': '123456',
  };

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

Widget makeTestable(Widget child, AuthRepository repository) {
  return MaterialApp(
    home: BlocProvider(
      create: (_) => AuthCubit(repository: repository),
      child: child,
    ),
  );
}

void main() {
  testWidgets('shows validation errors on empty login form', (tester) async {
    final repository = FakeAuthRepository();

    await tester.pumpWidget(
      makeTestable(const LoginScreen(), repository),
    );

    await tester.tap(find.text('Войти'));
    await tester.pump();

    expect(find.text('Введите email'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);
  });

  testWidgets('shows snackbar on wrong credentials', (tester) async {
    final repository = FakeAuthRepository();

    await tester.pumpWidget(
      makeTestable(const LoginScreen(), repository),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'user@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong123');
    await tester.tap(find.text('Войти'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Неверный email или пароль'), findsOneWidget);
  });
}
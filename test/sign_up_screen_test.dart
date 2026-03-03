import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kototinder/domain/repositories/auth_repository.dart';
import 'package:kototinder/presentation/cubits/auth_cubit.dart';
import 'package:kototinder/presentation/screens/sign_up_screen.dart';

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

Widget makeTestable(Widget child, AuthRepository repository) {
  return MaterialApp(
    home: BlocProvider(
      create: (_) => AuthCubit(repository: repository),
      child: child,
    ),
  );
}

void main() {
  testWidgets('shows validation error when passwords do not match', (tester) async {
    final repository = FakeAuthRepository();

    await tester.pumpWidget(
      makeTestable(const SignUpScreen(), repository),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'new@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), '654321');

    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pump();

    expect(find.text('Пароли не совпадают'), findsOneWidget);
  });

  testWidgets('successful sign up shows success snackbar', (tester) async {
    final repository = FakeAuthRepository();

    await tester.pumpWidget(
      makeTestable(const SignUpScreen(), repository),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'new@mail.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), '123456');

    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Аккаунт успешно зарегистрирован'), findsOneWidget);
  });
}
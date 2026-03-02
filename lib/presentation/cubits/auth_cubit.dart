import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit({
    required this.repository,
  }) : super(const AuthState());

  Future<void> checkAuthStatus() async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final isLoggedIn = await repository.isLoggedIn();
      final isRegistered = await repository.isRegistered();

      emit(
        state.copyWith(
          status: isLoggedIn
              ? AuthStatus.authenticated
              : AuthStatus.unauthenticated,
          isRegistered: isRegistered,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      await repository.signUp(email: email, password: password);

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          isRegistered: true,
          clearError: true,
        ),
      );

      return true;
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final success = await repository.login(
        email: email,
        password: password,
      );

      if (success) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            isRegistered: true,
            clearError: true,
          ),
        );
        return true;
      }

      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isRegistered: true,
          errorMessage: 'Неверный email или пароль',
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      await repository.logout();
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
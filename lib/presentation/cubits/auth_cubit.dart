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
      final currentUserEmail = await repository.getCurrentUserEmail();

      emit(
        state.copyWith(
          status: isLoggedIn
              ? AuthStatus.authenticated
              : AuthStatus.unauthenticated,
          isRegistered: isRegistered,
          currentUserEmail: currentUserEmail,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: _mapError(e),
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
      final currentUserEmail = await repository.getCurrentUserEmail();

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          isRegistered: true,
          currentUserEmail: currentUserEmail,
          clearError: true,
        ),
      );

      return true;
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: _mapError(e),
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
        final currentUserEmail = await repository.getCurrentUserEmail();

        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            isRegistered: true,
            currentUserEmail: currentUserEmail,
            clearError: true,
          ),
        );
        return true;
      }

      final isRegistered = await repository.isRegistered();

      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isRegistered: isRegistered,
          errorMessage: 'Неверный email или пароль',
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: _mapError(e),
        ),
      );
      return false;
    }
  }

  Future<void> logout() async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      await repository.logout();
      final isRegistered = await repository.isRegistered();

      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isRegistered: isRegistered,
          clearError: true,
          clearCurrentUser: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: _mapError(e),
        ),
      );
    }
  }

  String _mapError(Object error) {
    final raw = error.toString();

    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '');
    }

    return raw;
  }
}
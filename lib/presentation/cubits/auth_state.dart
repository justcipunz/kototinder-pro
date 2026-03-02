enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  failure,
}

class AuthState {
  final AuthStatus status;
  final bool isRegistered;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.isRegistered = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    bool? isRegistered,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      isRegistered: isRegistered ?? this.isRegistered,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
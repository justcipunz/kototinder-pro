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
  final String? currentUserEmail;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.isRegistered = false,
    this.currentUserEmail,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    bool? isRegistered,
    String? currentUserEmail,
    String? errorMessage,
    bool clearError = false,
    bool clearCurrentUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      isRegistered: isRegistered ?? this.isRegistered,
      currentUserEmail:
          clearCurrentUser ? null : (currentUserEmail ?? this.currentUserEmail),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
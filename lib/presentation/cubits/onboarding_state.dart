enum OnboardingStatus {
  initial,
  loading,
  ready,
  failure,
}

class OnboardingState {
  final OnboardingStatus status;
  final bool isCompleted;
  final String? errorMessage;

  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.isCompleted = false,
    this.errorMessage,
  });

  OnboardingState copyWith({
    OnboardingStatus? status,
    bool? isCompleted,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
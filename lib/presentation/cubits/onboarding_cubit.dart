import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/onboarding_repository.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingRepository repository;

  OnboardingCubit({
    required this.repository,
  }) : super(const OnboardingState());

  Future<void> loadStatus() async {
    emit(state.copyWith(status: OnboardingStatus.loading, clearError: true));

    try {
      final isCompleted = await repository.isCompleted();
      emit(
        state.copyWith(
          status: OnboardingStatus.ready,
          isCompleted: isCompleted,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> completeOnboarding() async {
    emit(state.copyWith(status: OnboardingStatus.loading, clearError: true));

    try {
      await repository.complete();
      emit(
        state.copyWith(
          status: OnboardingStatus.ready,
          isCompleted: true,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
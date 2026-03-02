import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../presentation/cubits/auth_cubit.dart';
import '../presentation/cubits/auth_state.dart';
import '../presentation/cubits/onboarding_cubit.dart';
import '../presentation/cubits/onboarding_state.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/main_screen.dart';
import '../presentation/screens/onboarding_screen.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, onboardingState) {
        switch (onboardingState.status) {
          case OnboardingStatus.initial:
          case OnboardingStatus.loading:
            return const _StartupLoadingScreen();

          case OnboardingStatus.failure:
            return _StartupErrorScreen(
              message:
                  onboardingState.errorMessage ??
                  'Не удалось загрузить приложение',
              onRetry: () {
                context.read<OnboardingCubit>().loadStatus();
              },
            );

          case OnboardingStatus.ready:
            if (!onboardingState.isCompleted) {
              return const OnboardingScreen();
            }

            return BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState.status == AuthStatus.initial) {
                  return const _StartupLoadingScreen();
                }

                if (authState.status == AuthStatus.authenticated) {
                  return const MainScreen();
                }

                return const LoginScreen();
              },
            );
        }
      },
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StartupErrorScreen({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text(
                'Ошибка запуска',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
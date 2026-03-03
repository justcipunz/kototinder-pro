import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/datasources/auth_local_data_source.dart';
import '../data/datasources/cat_remote_data_source.dart';
import '../data/datasources/favorites_local_data_source.dart';
import '../data/datasources/onboarding_local_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/cats_repository_impl.dart';
import '../data/repositories/onboarding_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/cats_repository.dart';
import '../domain/repositories/onboarding_repository.dart';
import '../presentation/cubits/auth_cubit.dart';
import '../presentation/cubits/cats_cubit.dart';
import '../presentation/cubits/onboarding_cubit.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthLocalDataSource>(
          create: (_) => AuthLocalDataSource(),
        ),
        RepositoryProvider<CatRemoteDataSource>(
          create: (_) => CatRemoteDataSource(),
        ),
        RepositoryProvider<FavoritesLocalDataSource>(
          create: (context) => FavoritesLocalDataSource(
            authLocalDataSource: context.read<AuthLocalDataSource>(),
          ),
        ),
        RepositoryProvider<CatsRepository>(
          create: (context) => CatsRepositoryImpl(
            remoteDataSource: context.read<CatRemoteDataSource>(),
            favoritesLocalDataSource:
                context.read<FavoritesLocalDataSource>(),
          ),
        ),
        RepositoryProvider<OnboardingLocalDataSource>(
          create: (_) => OnboardingLocalDataSource(),
        ),
        RepositoryProvider<OnboardingRepository>(
          create: (context) => OnboardingRepositoryImpl(
            localDataSource: context.read<OnboardingLocalDataSource>(),
          ),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            localDataSource: context.read<AuthLocalDataSource>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<CatsCubit>(
            lazy: false,
            create: (context) => CatsCubit(
              repository: context.read<CatsRepository>(),
            ),
          ),
          BlocProvider<OnboardingCubit>(
            lazy: false,
            create: (context) => OnboardingCubit(
              repository: context.read<OnboardingRepository>(),
            )..loadStatus(),
          ),
          BlocProvider<AuthCubit>(
            lazy: false,
            create: (context) => AuthCubit(
              repository: context.read<AuthRepository>(),
            )..checkAuthStatus(),
          ),
        ],
        child: child,
      ),
    );
  }
}
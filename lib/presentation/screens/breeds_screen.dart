import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/cat_remote_data_source.dart';
import '../../data/datasources/favorites_local_data_source.dart';
import '../../data/repositories/cats_repository_impl.dart';
import '../../utils/error_handler.dart';
import '../cubits/cats_cubit.dart';
import '../cubits/cats_state.dart';
import 'details_screen.dart';

class BreedsScreen extends StatelessWidget {
  const BreedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CatsCubit(
        repository: CatsRepositoryImpl(
          remoteDataSource: CatRemoteDataSource(),
          favoritesLocalDataSource: FavoritesLocalDataSource(),
        ),
      )..loadBreeds(),
      child: const _BreedsView(),
    );
  }
}

class _BreedsView extends StatelessWidget {
  const _BreedsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Породы котиков')),
      body: BlocBuilder<CatsCubit, CatsState>(
        builder: (context, state) {
          if (state.status == CatsStatus.loading ||
              state.status == CatsStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CatsStatus.failure) {
            final errorText = ErrorHandler.getErrorMessage(
              Exception(state.errorMessage ?? 'Неизвестная ошибка'),
            );

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_off,
                      size: 64,
                      color: Colors.redAccent.shade200,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Не удалось загрузить породы',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorText,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        context.read<CatsCubit>().loadBreeds();
                      },
                      child: const Text('Обновить'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.breeds.isEmpty) {
            return const Center(child: Text('Породы не найдены'));
          }

          final breeds = state.breeds;

          return ListView.builder(
            itemCount: breeds.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final breed = breeds[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: breed.imageUrl != null
                        ? CachedNetworkImageProvider(breed.imageUrl!)
                        : null,
                    child: breed.imageUrl == null
                        ? const Icon(Icons.pets, color: Colors.grey)
                        : null,
                  ),
                  title: Text(
                    breed.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    breed.origin,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailsScreen(
                          breed: breed,
                          imageUrl: breed.imageUrl,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
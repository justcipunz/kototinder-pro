import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/error_handler.dart';
import '../cubits/cats_cubit.dart';
import '../cubits/cats_state.dart';
import 'details_screen.dart';

class BreedsScreen extends StatefulWidget {
  const BreedsScreen({super.key});

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<CatsCubit>();
      if (cubit.state.breeds.isEmpty) {
        cubit.loadBreeds();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Породы котиков')),
      body: BlocBuilder<CatsCubit, CatsState>(
        builder: (context, state) {
          final isInitialBreedsLoading =
              state.breeds.isEmpty &&
              (state.status == CatsStatus.loading ||
                  state.status == CatsStatus.initial);

          if (isInitialBreedsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CatsStatus.failure && state.breeds.isEmpty) {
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
              final imageUrl = breed.imageUrl;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(8),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: imageUrl != null
                        ? CachedNetworkImageProvider(imageUrl)
                        : null,
                    child: imageUrl == null
                        ? const Icon(Icons.pets, color: Colors.grey)
                        : null,
                  ),
                  title: Text(
                    breed.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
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
                          imageUrl: imageUrl,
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
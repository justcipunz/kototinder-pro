import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cat.dart';
import '../../domain/repositories/cats_repository.dart';
import 'cats_state.dart';

class CatsCubit extends Cubit<CatsState> {
  final CatsRepository repository;

  CatsCubit({required this.repository}) : super(const CatsState());

  Future<void> loadBreeds() async {
    emit(state.copyWith(status: CatsStatus.loading, errorMessage: null));

    try {
      final breeds = await repository.getBreeds();
      emit(
        state.copyWith(
          status: CatsStatus.success,
          breeds: breeds,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CatsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<List<Cat>> fetchInitialDeck({int limit = 10}) async {
    emit(
      state.copyWith(
        status: CatsStatus.loading,
        errorMessage: null,
      ),
    );

    try {
      final cats = await repository.getCatBatch(limit: limit);
      final favorites = await repository.getFavoriteCats();

      emit(
        state.copyWith(
          status: CatsStatus.success,
          favoriteCats: favorites,
          errorMessage: null,
        ),
      );

      return cats;
    } catch (e) {
      emit(
        state.copyWith(
          status: CatsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      rethrow;
    }
  }

  Future<List<Cat>> fetchMoreDeck({int limit = 10}) async {
    if (state.isLoadingMore) return [];

    emit(state.copyWith(isLoadingMore: true));

    try {
      final cats = await repository.getCatBatch(limit: limit);

      emit(
        state.copyWith(
          isLoadingMore: false,
          status: CatsStatus.success,
        ),
      );

      return cats;
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          status: CatsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
      return [];
    }
  }

  Future<void> loadFavorites() async {
    try {
      final favorites = await repository.getFavoriteCats();
      emit(
        state.copyWith(
          favoriteCats: favorites,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> addToFavorites(Cat cat) async {
    final alreadyExists = state.favoriteCats.any((item) => item.id == cat.id);
    if (alreadyExists) return;

    final updatedFavorites = [...state.favoriteCats, cat];
    await repository.saveFavoriteCats(updatedFavorites);
    emit(state.copyWith(favoriteCats: updatedFavorites));
  }

  Future<void> removeFromFavorites(Cat cat) async {
    final updatedFavorites =
        state.favoriteCats.where((item) => item.id != cat.id).toList();

    await repository.saveFavoriteCats(updatedFavorites);
    emit(state.copyWith(favoriteCats: updatedFavorites));
  }
}
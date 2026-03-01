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

  Future<void> loadInitialCats() async {
    emit(
      state.copyWith(
        status: CatsStatus.loading,
        errorMessage: null,
        cats: [],
      ),
    );

    try {
      final cats = await repository.getCatBatch();
      final favorites = await repository.getFavoriteCats();

      emit(
        state.copyWith(
          status: CatsStatus.success,
          cats: cats,
          favoriteCats: favorites,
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

  Future<void> loadMoreCats() async {
    if (state.isLoadingMore) return;

    try {
      emit(state.copyWith(isLoadingMore: true));

      final newCats = await repository.getCatBatch();

      emit(
        state.copyWith(
          status: CatsStatus.success,
          cats: [...state.cats, ...newCats],
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  void removeCatById(String catId) {
    final updatedCats = state.cats.where((cat) => cat.id != catId).toList();

    emit(
      state.copyWith(
        status: CatsStatus.success,
        cats: updatedCats,
      ),
    );
  }

  Cat? getCatAt(int index) {
    if (index < 0 || index >= state.cats.length) return null;
    return state.cats[index];
  }

  Future<void> loadFavorites() async {
    final favorites = await repository.getFavoriteCats();
    emit(state.copyWith(favoriteCats: favorites));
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
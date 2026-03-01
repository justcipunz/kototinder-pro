import '../../domain/entities/breed.dart';
import '../../domain/entities/cat.dart';

enum CatsStatus {
  initial,
  loading,
  success,
  failure,
}

class CatsState {
  final CatsStatus status;
  final List<Cat> cats;
  final List<Breed> breeds;
  final List<Cat> favoriteCats;
  final String? errorMessage;
  final bool isLoadingMore;

  const CatsState({
    this.status = CatsStatus.initial,
    this.cats = const [],
    this.breeds = const [],
    this.favoriteCats = const [],
    this.errorMessage,
    this.isLoadingMore = false,
  });

  CatsState copyWith({
    CatsStatus? status,
    List<Cat>? cats,
    List<Breed>? breeds,
    List<Cat>? favoriteCats,
    String? errorMessage,
    bool? isLoadingMore,
  }) {
    return CatsState(
      status: status ?? this.status,
      cats: cats ?? this.cats,
      breeds: breeds ?? this.breeds,
      favoriteCats: favoriteCats ?? this.favoriteCats,
      errorMessage: errorMessage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
import '../entities/breed.dart';
import '../entities/cat.dart';

abstract class CatsRepository {
  Future<List<Cat>> getCatBatch({int limit = 5});
  Future<List<Breed>> getBreeds();

  Future<List<Cat>> getFavoriteCats();
  Future<void> saveFavoriteCats(List<Cat> cats);
}
import '../../domain/entities/breed.dart';
import '../../domain/entities/cat.dart';
import '../../domain/repositories/cats_repository.dart';
import '../datasources/cat_remote_data_source.dart';
import '../datasources/favorites_local_data_source.dart';
import '../models/cat_model.dart';

class CatsRepositoryImpl implements CatsRepository {
  final CatRemoteDataSource remoteDataSource;
  final FavoritesLocalDataSource favoritesLocalDataSource;

  CatsRepositoryImpl({
    required this.remoteDataSource,
    required this.favoritesLocalDataSource,
  });

  @override
  Future<List<Cat>> getCatBatch({int limit = 5}) async {
    final models = await remoteDataSource.getCatBatch(limit: limit);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Breed>> getBreeds() async {
    final models = await remoteDataSource.getBreeds();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Cat>> getFavoriteCats() async {
    final models = await favoritesLocalDataSource.getFavoriteCats();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> saveFavoriteCats(List<Cat> cats) async {
    final models = cats.map((cat) => CatModel.fromEntity(cat)).toList();
    await favoritesLocalDataSource.saveFavoriteCats(models);
  }
}
import '../../domain/entities/cat.dart';
import 'breed_model.dart';

class CatModel {
  final String id;
  final String url;
  final BreedModel? breed;

  const CatModel({
    required this.id,
    required this.url,
    this.breed,
  });

  factory CatModel.fromJson(Map<String, dynamic> json) {
    BreedModel? extractedBreed;

    if (json['breeds'] != null &&
        json['breeds'] is List &&
        (json['breeds'] as List).isNotEmpty) {
      try {
        extractedBreed = BreedModel.fromJson(json['breeds'][0]);
      } catch (_) {
        extractedBreed = null;
      }
    }

    return CatModel(
      id: json['id'] ?? 'unknown_id',
      url: json['url'] ?? '',
      breed: extractedBreed,
    );
  }

  factory CatModel.fromStorageJson(Map<String, dynamic> json) {
    return CatModel(
      id: json['id'] ?? 'unknown_id',
      url: json['url'] ?? '',
      breed: json['breed'] != null
          ? BreedModel.fromStorageJson(json['breed'])
          : null,
    );
  }

  Map<String, dynamic> toStorageJson() {
    return {
      'id': id,
      'url': url,
      'breed': breed?.toStorageJson(),
    };
  }

  Cat toEntity() {
    return Cat(
      id: id,
      url: url,
      breed: breed?.toEntity(),
    );
  }

  factory CatModel.fromEntity(Cat cat) {
    final breedEntity = cat.breed;

    return CatModel(
      id: cat.id,
      url: cat.url,
      breed: breedEntity != null ? BreedModel.fromEntity(breedEntity) : null,
    );
  }
}
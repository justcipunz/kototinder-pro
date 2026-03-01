import '../../domain/entities/breed.dart';

class BreedModel {
  final String id;
  final String name;
  final String description;
  final String temperament;
  final String origin;
  final String lifeSpan;
  final String weightMetric;
  final String? imageUrl;

  const BreedModel({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    required this.origin,
    required this.lifeSpan,
    required this.weightMetric,
    this.imageUrl,
  });

  factory BreedModel.fromJson(Map<String, dynamic> json) {
    String weight = 'Unknown';
    if (json['weight'] != null && json['weight'] is Map) {
      weight = json['weight']['metric'] ?? 'Unknown';
    }

    String? imgUrl;
    if (json['image'] != null && json['image']['url'] != null) {
      imgUrl = json['image']['url'];
    }

    return BreedModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Неизвестная порода',
      description: json['description'] ?? 'Описание отсутствует',
      temperament: json['temperament'] ?? 'Характер не указан',
      origin: json['origin'] ?? 'Неизвестно',
      lifeSpan: json['life_span'] ?? '?',
      weightMetric: weight,
      imageUrl: imgUrl,
    );
  }

  factory BreedModel.fromStorageJson(Map<String, dynamic> json) {
    return BreedModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Неизвестная порода',
      description: json['description'] ?? 'Описание отсутствует',
      temperament: json['temperament'] ?? 'Характер не указан',
      origin: json['origin'] ?? 'Неизвестно',
      lifeSpan: json['lifeSpan'] ?? '?',
      weightMetric: json['weightMetric'] ?? 'Unknown',
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toStorageJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'temperament': temperament,
      'origin': origin,
      'lifeSpan': lifeSpan,
      'weightMetric': weightMetric,
      'imageUrl': imageUrl,
    };
  }

  Breed toEntity() {
    return Breed(
      id: id,
      name: name,
      description: description,
      temperament: temperament,
      origin: origin,
      lifeSpan: lifeSpan,
      weightMetric: weightMetric,
      imageUrl: imageUrl,
    );
  }

  factory BreedModel.fromEntity(Breed breed) {
    return BreedModel(
      id: breed.id,
      name: breed.name,
      description: breed.description,
      temperament: breed.temperament,
      origin: breed.origin,
      lifeSpan: breed.lifeSpan,
      weightMetric: breed.weightMetric,
      imageUrl: breed.imageUrl,
    );
  }
}
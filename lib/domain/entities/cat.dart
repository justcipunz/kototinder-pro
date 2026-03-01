import 'breed.dart';

class Cat {
  final String id;
  final String url;
  final Breed? breed;

  const Cat({
    required this.id,
    required this.url,
    this.breed,
  });
}
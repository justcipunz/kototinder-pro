import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_local_data_source.dart';
import '../models/cat_model.dart';

class FavoritesLocalDataSource {
  final AuthLocalDataSource authLocalDataSource;

  FavoritesLocalDataSource({
    required this.authLocalDataSource,
  });

  Future<List<CatModel>> getFavoriteCats() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getFavoritesKey();

    if (key == null) {
      return [];
    }

    final jsonList = prefs.getStringList(key) ?? [];

    return jsonList
        .map((item) => CatModel.fromStorageJson(jsonDecode(item)))
        .toList();
  }

  Future<void> saveFavoriteCats(List<CatModel> cats) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _getFavoritesKey();

    if (key == null) {
      return;
    }

    final jsonList = cats.map((cat) => jsonEncode(cat.toStorageJson())).toList();
    await prefs.setStringList(key, jsonList);
  }

  Future<String?> _getFavoritesKey() async {
    final email = await authLocalDataSource.getCurrentUserEmail();

    if (email == null || email.isEmpty) {
      return null;
    }

    final safeEmail = _sanitizeEmail(email);
    return 'favorite_cats_$safeEmail';
  }

  String _sanitizeEmail(String email) {
    return email
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_');
  }
}
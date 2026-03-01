import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cat_model.dart';

class FavoritesLocalDataSource {
  static const String _favoritesKey = 'favorite_cats';

  Future<List<CatModel>> getFavoriteCats() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_favoritesKey) ?? [];

    return jsonList
        .map((item) => CatModel.fromStorageJson(jsonDecode(item)))
        .toList();
  }

  Future<void> saveFavoriteCats(List<CatModel> cats) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = cats.map((cat) => jsonEncode(cat.toStorageJson())).toList();
    await prefs.setStringList(_favoritesKey, jsonList);
  }
}
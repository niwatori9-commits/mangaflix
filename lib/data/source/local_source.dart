import 'dart:convert';
import 'package:manga_kuru/model/manga.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSource {
  static const _keyFavorites = 'favorites';

  Future<List<Manga>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyFavorites);
    if (jsonStr == null) return [];
    final list = json.decode(jsonStr) as List<dynamic>;
    return list.map((e) => Manga.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveFavorites(List<Manga> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = json.encode(favorites.map((m) => m.toJson()).toList());
    await prefs.setString(_keyFavorites, jsonStr);
  }

  Future<void> addFavorite(Manga manga) async {
    final favorites = await loadFavorites();
    final exists = favorites.any((m) => m.id == manga.id);
    if (!exists) {
      favorites.add(manga);
      await saveFavorites(favorites);
    }
  }

  Future<void> removeFavorite(String mangaId) async {
    final favorites = await loadFavorites();
    favorites.removeWhere((m) => m.id == mangaId);
    await saveFavorites(favorites);
  }

  Future<bool> isFavorite(String mangaId) async {
    final favorites = await loadFavorites();
    return favorites.any((m) => m.id == mangaId);
  }
}

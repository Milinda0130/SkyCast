import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider with ChangeNotifier {
  List<String> _favoriteCities = [];
  List<String> get favoriteCities => _favoriteCities;

  FavoritesProvider() {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteCities = prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> addCity(String city) async {
    if (!_favoriteCities.contains(city)) {
      _favoriteCities.add(city);
      await _saveFavorites();
      notifyListeners();
    }
  }

  Future<void> removeCity(String city) async {
    _favoriteCities.remove(city);
    await _saveFavorites();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favoriteCities);
  }
}

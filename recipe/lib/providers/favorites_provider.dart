import 'package:flutter/material.dart';
import '../data/favorites_storage.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesStorage _storage;
  Set<int> _favoriteIds = {};
  bool _isLoaded = false;

  FavoritesProvider(this._storage);

  Set<int> get favoriteIds => _favoriteIds;
  Set<int> get ids => favoriteIds;
  bool get isLoaded => _isLoaded;

  bool isFavorite(int id) {
    if (!_isLoaded) return false;
    return _favoriteIds.contains(id);
  }

  Future<void> init() async {
    _favoriteIds = await _storage.load();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleFavorite(int id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();
    await _storage.save(_favoriteIds);
  }

  Future<void> toggle(int id) => toggleFavorite(id);
}
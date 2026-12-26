import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const String _key = 'favorite_recipe_ids';

  Future<Set<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = prefs.getStringList(_key) ?? [];
    return list.map((e) => int.parse(e)).toSet();
  }

  Future<void> save(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> list = ids.map((e) => e.toString()).toList();
    await prefs.setStringList(_key, list);
  }
}
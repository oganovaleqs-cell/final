import 'package:flutter/material.dart';
import '../data/theme_storage.dart';

class ThemeProvider extends ChangeNotifier {
  final ThemeStorage _storage;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider(this._storage);

  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    _themeMode = await _storage.load();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.save(mode);
  }
}
import 'package:flutter/material.dart';
import '../data/shopping_storage.dart';
import '../models/shopping_item.dart';

class ShoppingListProvider extends ChangeNotifier {
  final ShoppingStorage _storage;
  List<ShoppingItem> _items = [];

  ShoppingListProvider(this._storage);

  List<ShoppingItem> get items {
    final unbought = _items.where((item) => !item.isBought).toList();
    final bought = _items.where((item) => item.isBought).toList();
    return [...unbought, ...bought];
  }

  int get unboughtCount => _items.where((item) => !item.isBought).length;
  bool get hasBoughtItems => _items.any((item) => item.isBought);

  bool containsItem(String name) {
    final normalized = name.trim().toLowerCase();
    return _items.any((item) => item.name.trim().toLowerCase() == normalized);
  }

  Future<void> init() async {
    _items = await _storage.load();
    notifyListeners();
  }

  Future<bool> addItem(String name) async {
    if (containsItem(name)) return false;
    _items.insert(0, ShoppingItem(name: name.trim()));
    notifyListeners();
    await _storage.save(_items);
    return true;
  }

  Future<int> addAll(List<String> names) async {
    int addedCount = 0;
    for (final name in names) {
      if (!containsItem(name)) {
        _items.insert(0, ShoppingItem(name: name.trim()));
        addedCount++;
      }
    }
    if (addedCount > 0) {
      notifyListeners();
      await _storage.save(_items);
    }
    return addedCount;
  }

  Future<void> toggleBought(ShoppingItem target) async {
    final index = _items.indexOf(target);
    if (index != -1) {
      _items[index].isBought = !_items[index].isBought;
      notifyListeners();
      await _storage.save(_items);
    }
  }

  Future<int> removeItem(ShoppingItem target) async {
    final index = _items.indexOf(target);
    if (index != -1) {
      _items.removeAt(index);
      notifyListeners();
      await _storage.save(_items);
    }
    return index;
  }

  Future<void> restoreItem(int index, ShoppingItem item) async {
    if (index >= 0 && index <= _items.length) {
      _items.insert(index, item);
    } else {
      _items.add(item);
    }
    notifyListeners();
    await _storage.save(_items);
  }

  Future<void> clearBought() async {
    _items.removeWhere((item) => item.isBought);
    notifyListeners();
    await _storage.save(_items);
  }
}
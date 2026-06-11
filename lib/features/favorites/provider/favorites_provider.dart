import 'package:flutter/material.dart';
import 'package:yosser/data/agri_content.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<CatalogItem> _items = [];

  List<CatalogItem> get items => _items;

  bool isFavorite(String id) {
    return _items.any((item) => item.id == id);
  }

  void toggleFavorite(CatalogItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items.removeAt(index);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeFavorite(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

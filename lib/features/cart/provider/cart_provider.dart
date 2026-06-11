// lib/features/cart/provider/cart_provider.dart
import 'package:flutter/material.dart';
import 'package:yosser/features/cart/data/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0, (sum, item) {
    final price = double.tryParse(item.unitPrice.replaceAll(' DT', '')) ?? 0;
    return sum + (price * item.quantity);
  });

  void addItem(CartItem newItem, {int quantity = 1}) {
    final existingIndex = _items.indexWhere((i) => i.id == newItem.id);
    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      int newQuantity = existing.quantity + quantity;
      if (newQuantity > existing.maxQuantity) {
        newQuantity = existing.maxQuantity;
      }
      _items[existingIndex] = existing.copyWith(quantity: newQuantity);
    } else {
      final qty = quantity > newItem.maxQuantity ? newItem.maxQuantity : quantity;
      _items.add(newItem.copyWith(quantity: qty));
    }
    notifyListeners(); // ✅ crucial
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void updateQuantity(String id, int quantity) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1) {
      final item = _items[index];
      if (quantity <= 0) {
        _items.removeAt(index);
      } else if (quantity > item.maxQuantity) {
        _items[index] = item.copyWith(quantity: item.maxQuantity);
      } else {
        _items[index] = item.copyWith(quantity: quantity);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
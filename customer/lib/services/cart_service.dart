import 'package:flutter/material.dart';

class CartService {
  // Singleton pattern
  static final CartService _instance = CartService._internal();
  static CartService get instance => _instance;

  CartService._internal();

  // The cart items
  final List<Map<String, dynamic>> _items = [];

  // ValueNotifier to notify listeners of changes
  final ValueNotifier<List<Map<String, dynamic>>> cartNotifier = ValueNotifier([]);

  List<Map<String, dynamic>> get items => _items;

  void addToCart(Map<String, dynamic> item) {
    _items.add(item);
    cartNotifier.value = List.from(_items); // Trigger update
  }

  void removeFromCart(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      cartNotifier.value = List.from(_items); // Trigger update
    }
  }

  void clearCart() {
    _items.clear();
    cartNotifier.value = [];
  }
}

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  int get totalItems =>
      _items.values.fold(0, (total, item) => total + item.quantity);
  int get total => _items.values.fold(0, (sum, item) => sum + item.subtotal);
  bool get isEmpty => _items.isEmpty;

  bool add(Product product) {
    if (!product.available) return false;
    final item = _items[product.id];
    _items[product.id] = item == null
        ? CartItem(product: product, quantity: 1, unitPrice: product.price)
        : item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
    return true;
  }

  void increase(String productId) {
    final item = _items[productId];
    if (item == null || !item.product.available) return;
    _items[productId] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
  }

  void decrease(String productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}

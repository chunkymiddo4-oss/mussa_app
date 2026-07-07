// lib/services/cart_service.dart

import '../models/cake_model.dart';

class CartService {
  static final CartService instance = CartService._();
  CartService._();

  final List<CartItem> items = [];
  final List<void Function()> _listeners = [];

  void addListener(void Function() cb) => _listeners.add(cb);
  void removeListener(void Function() cb) => _listeners.remove(cb);
  void _notify() {
    for (final cb in List.of(_listeners)) cb();
  }

  void addItem(CakeItem cake, String size, String weight, double price, int qty) {
    CartItem? existing;
    for (final i in items) {
      if (i.cake.name == cake.name && i.size == size) { existing = i; break; }
    }
    if (existing != null) {
      existing.quantity += qty;
    } else {
      items.add(CartItem(cake: cake, size: size, weight: weight, price: price, quantity: qty));
    }
    _notify();
  }

  void removeItem(CartItem item) { items.remove(item); _notify(); }

  void updateQuantity(CartItem item, int newQty) {
    if (newQty <= 0) { removeItem(item); } else { item.quantity = newQty; _notify(); }
  }

  void clear() { items.clear(); _notify(); }

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.price * i.quantity);
  double get deliveryFee => items.isEmpty ? 0.0 : 5000.0;   // Tsh 5,000
  double get total => subtotal + deliveryFee;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
}
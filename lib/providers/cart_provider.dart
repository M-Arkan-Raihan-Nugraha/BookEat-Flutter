import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/menu_item_model.dart';

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartItem {
  final MenuItemModel menuItem;
  final int qty;

  const CartItem({required this.menuItem, required this.qty});

  double get totalPrice => menuItem.price * qty;

  CartItem copyWith({int? qty}) {
    return CartItem(
      menuItem: menuItem,
      qty: qty ?? this.qty,
    );
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(MenuItemModel item) {
    final index = state.indexWhere((c) => c.menuItem.id == item.id);
    if (index >= 0) {
      // Increase quantity
      final updated = [...state];
      updated[index] = updated[index].copyWith(qty: updated[index].qty + 1);
      state = updated;
    } else {
      state = [...state, CartItem(menuItem: item, qty: 1)];
    }
  }

  void removeItem(String menuItemId) {
    state = state.where((c) => c.menuItem.id != menuItemId).toList();
  }

  void updateQuantity(String menuItemId, int qty) {
    if (qty <= 0) {
      removeItem(menuItemId);
      return;
    }
    final index = state.indexWhere((c) => c.menuItem.id == menuItemId);
    if (index >= 0) {
      final updated = [...state];
      updated[index] = updated[index].copyWith(qty: qty);
      state = updated;
    }
  }

  void clearCart() {
    state = [];
  }

  double get totalAmount =>
      state.fold(0, (sum, item) => sum + item.totalPrice);

  int get totalItems => state.fold(0, (sum, item) => sum + item.qty);
}

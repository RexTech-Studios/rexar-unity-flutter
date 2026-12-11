import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// One product in the cart and how many of it.
class CartLine {
  const CartLine(this.product, this.quantity);

  final Product product;
  final int quantity;

  int get total => product.price * quantity;
}

/// App-wide cart shared by every page. [count] is the total number of items
/// (what the cart badge shows); [lines] holds the individual products.
class Cart {
  Cart._();

  static const maxPerLine = 10;

  static final count = ValueNotifier<int>(0);
  static final lines = ValueNotifier<List<CartLine>>(const []);

  static int get subtotal => lines.value.fold(0, (sum, l) => sum + l.total);

  static void _publish(List<CartLine> next) {
    lines.value = List.unmodifiable(next);
    count.value = next.fold(0, (sum, l) => sum + l.quantity);
  }

  static void add(Product product, int quantity) {
    final next = [...lines.value];
    final i = next.indexWhere((l) => l.product.name == product.name);
    if (i == -1) {
      next.add(CartLine(product, quantity.clamp(1, maxPerLine)));
    } else {
      next[i] = CartLine(
        product,
        (next[i].quantity + quantity).clamp(1, maxPerLine),
      );
    }
    _publish(next);
  }

  /// Sets a line's quantity; zero or less removes it.
  static void setQuantity(Product product, int quantity) {
    final next = [...lines.value];
    final i = next.indexWhere((l) => l.product.name == product.name);
    if (i == -1) return;
    if (quantity <= 0) {
      next.removeAt(i);
    } else {
      next[i] = CartLine(product, quantity.clamp(1, maxPerLine));
    }
    _publish(next);
  }

  static void remove(Product product) => setQuantity(product, 0);

  static void clear() => _publish(const []);
}

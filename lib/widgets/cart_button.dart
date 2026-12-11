import 'package:flutter/material.dart';

import '../pages/cart_page.dart';
import '../state/cart.dart';
import 'pressable.dart';

/// Cart icon with a live item-count badge.
class CartButton extends StatelessWidget {
  const CartButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: IconButton(
        tooltip: 'Cart',
        onPressed:
            onPressed ??
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const CartPage())),
        icon: ValueListenableBuilder<int>(
          valueListenable: Cart.count,
          builder: (_, n, child) => Badge(
            isLabelVisible: n > 0,
            label: Text('$n'),
            backgroundColor: const Color(0xFF8A5A3C),
            child: child,
          ),
          child: const Icon(
            Icons.shopping_cart_outlined,
            size: 26,
            color: Color(0xFF2B2622),
          ),
        ),
      ),
    );
  }
}

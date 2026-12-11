import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart.dart';
import '../widgets/asset_photo.dart';
import '../widgets/pressable.dart';

const _bg = Color(0xFFF8F5F0);
const _ink = Color(0xFF2B2622);
const _brown = Color(0xFF8A5A3C);
const _grey = Color(0xFF8B8580);
const _chipBg = Color(0xFFEFEDF0);

/// The shopping cart: line items with quantity controls and a subtotal.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CartLine>>(
      valueListenable: Cart.lines,
      builder: (context, lines, _) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          foregroundColor: _ink,
          centerTitle: true,
          title: const Text(
            'Your cart',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            if (lines.isNotEmpty)
              Pressable(
                child: TextButton(
                  onPressed: Cart.clear,
                  child: const Text('Clear', style: TextStyle(color: _brown)),
                ),
              ),
          ],
        ),
        bottomNavigationBar: lines.isEmpty ? null : _checkoutBar(context),
        body: lines.isEmpty
            ? _empty(context)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: lines.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _LineTile(line: lines[i]),
              ),
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_cart_outlined, size: 64, color: _grey),
          const SizedBox(height: 16),
          const Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Add something you love from the shop.',
            style: TextStyle(color: _grey),
          ),
          const SizedBox(height: 20),
          Pressable(
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _brown),
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Continue shopping'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _checkoutBar(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(fontSize: 12, color: _grey),
                ),
                Text(
                  formatRupees(Cart.subtotal),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Pressable(
                pressedScale: 0.97,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _brown,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Checkout screen is not built yet.'),
                      ),
                    ),
                  child: const Text(
                    'Checkout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final p = line.product;
    return Dismissible(
      key: ValueKey(p.name),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => Cart.remove(p),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFC0392B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 80,
                height: 80,
                child: AssetPhoto(p.image, iconSize: 28, cacheWidth: 240),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupees(p.price),
                    style: const TextStyle(fontSize: 13, color: _grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _stepper(),
                      const Spacer(),
                      Text(
                        formatRupees(line.total),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepper() => Container(
    decoration: BoxDecoration(
      color: _chipBg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepButton(
          Icons.remove,
          'Decrease quantity',
          () => Cart.setQuantity(line.product, line.quantity - 1),
        ),
        SizedBox(
          width: 24,
          child: Text(
            '${line.quantity}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        _stepButton(
          Icons.add,
          'Increase quantity',
          line.quantity < Cart.maxPerLine
              ? () => Cart.setQuantity(line.product, line.quantity + 1)
              : null,
        ),
      ],
    ),
  );

  Widget _stepButton(IconData icon, String tip, VoidCallback? onTap) =>
      Pressable(
        enabled: onTap != null,
        pressedScale: 0.85,
        child: IconButton(
          tooltip: tip,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 18),
          onPressed: onTap,
        ),
      );
}

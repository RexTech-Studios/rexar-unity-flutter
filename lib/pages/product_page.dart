import 'package:flutter/material.dart';

import '../ar/ar_view_page.dart';
import '../models/product.dart';
import '../state/cart.dart';
import '../widgets/asset_photo.dart';
import '../widgets/cart_button.dart';
import 'cart_page.dart';
import '../widgets/pressable.dart';

const _ink = Color(0xFF2B2622);
const _brown = Color(0xFF8A5A3C);
const _grey = Color(0xFF8B8580);
const _chipBg = Color(0xFFEFEDF0);
const _line = Color(0xFFE8E1D8);

/// Detail page for a single product.
class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _photo = 0;
  int _qty = 1;

  Product get p => widget.product;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text(message)),
      );
  }

  void _add() {
    Cart.add(p, _qty);
    _toast('$_qty × ${p.name} added to cart');
  }

  void _buyNow() {
    Cart.add(p, _qty);
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CartPage()));
  }

  @override
  Widget build(BuildContext context) {
    final gallery = p.gallery;
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _bottomBar(),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                Pressable(
                  child: IconButton(
                    icon: const Icon(Icons.chevron_left, size: 30, color: _ink),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
                const Spacer(),
                const CartButton(),
              ],
            ),
            const SizedBox(height: 4),
            _searchBar(),
            const SizedBox(height: 20),
            _hero(gallery[_photo]),
            if (gallery.length > 1) ...[
              const SizedBox(height: 12),
              _thumbs(gallery),
            ],
            const SizedBox(height: 22),
            if (p.series != null || p.edition != null) _seriesRow(),
            const SizedBox(height: 10),
            Text(
              p.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.55,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            if (p.rating != null) _ratingRow(),
            if (p.description != null) ...[
              const SizedBox(height: 20),
              Text(
                p.description!,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Color(0xFF5E5852),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _searchBar() => Pressable(pressedScale: 0.98, child: _searchBarBody());

  Widget _searchBarBody() => Material(
    color: Colors.white,
    shape: const StadiumBorder(side: BorderSide(color: _line)),
    elevation: 1.5,
    shadowColor: Colors.black26,
    child: InkWell(
      customBorder: const StadiumBorder(),
      // Search lives on the shop list, so go back to it.
      onTap: () => Navigator.maybePop(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            const Icon(Icons.search, size: 22, color: _grey),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Search sculptural vases, wall sconces, wood pots...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _grey, fontSize: 13),
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _chipBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.tune, size: 19, color: _ink),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _hero(String path) => AspectRatio(
    aspectRatio: 300 / 315,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: SizedBox.expand(
              key: ValueKey(path),
              child: AssetPhoto(path, iconSize: 72),
            ),
          ),
          if (p.highlight != null)
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(radius: 3.5, backgroundColor: _brown),
                    const SizedBox(width: 8),
                    Text(
                      p.highlight!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            right: 14,
            bottom: 14,
            child: Pressable(
              child: Material(
                color: _ink.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => openRoomView(context, p),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.view_in_ar_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'View in Room 3D',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _thumbs(List<String> gallery) => Row(
    children: [
      for (var i = 0; i < gallery.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _photo = i),
            child: Pressable(
              pressedScale: 0.92,
              child: AspectRatio(
                aspectRatio: 1.05,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: i == _photo ? _brown : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AssetPhoto(gallery[i], iconSize: 22),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  Widget _seriesRow() => Row(
    children: [
      if (p.series != null)
        Expanded(
          child: Text(
            p.series!,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: _brown,
            ),
          ),
        )
      else
        const Spacer(),
      if (p.edition != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _chipBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            p.edition!,
            style: const TextStyle(fontSize: 12, color: Color(0xFF5E5852)),
          ),
        ),
    ],
  );

  Widget _ratingRow() => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    runSpacing: 4,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFBE3CF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 16, color: _ink),
            const SizedBox(width: 3),
            Text(
              p.rating!.toStringAsFixed(1),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      if (p.collectors != null)
        Text(
          '(${p.collectors} collectors)',
          style: const TextStyle(fontSize: 13, color: _grey),
        ),
      if (p.recommend != null) ...[
        const Text('•', style: TextStyle(color: _grey)),
        Text(
          '${p.recommend}% recommend',
          style: const TextStyle(fontSize: 13, color: _brown),
        ),
      ],
    ],
  );

  Widget _bottomBar() => Container(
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
            _stepper(),
            const SizedBox(width: 10),
            Pressable(
              child: Material(
                color: _chipBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _add,
                  child: const SizedBox(
                    height: 52,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 18,
                            color: _ink,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Pressable(
                pressedScale: 0.97,
                child: FilledButton(
                  onPressed: _buyNow,
                  style: FilledButton.styleFrom(
                    backgroundColor: _brown,
                    minimumSize: const Size.fromHeight(52),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Buy Now  ${formatRupees(p.price * _qty)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _stepper() => Container(
    height: 52,
    decoration: BoxDecoration(
      color: _chipBg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pressable(
          enabled: _qty > 1,
          child: IconButton(
            tooltip: 'Decrease quantity',
            icon: const Icon(Icons.remove, size: 20),
            onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
          ),
        ),
        SizedBox(
          width: 22,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: Text(
              '$_qty',
              key: ValueKey(_qty),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        Pressable(
          enabled: _qty < 10,
          child: IconButton(
            tooltip: 'Increase quantity',
            icon: const Icon(Icons.add, size: 20),
            onPressed: _qty < 10 ? () => setState(() => _qty++) : null,
          ),
        ),
      ],
    ),
  );
}

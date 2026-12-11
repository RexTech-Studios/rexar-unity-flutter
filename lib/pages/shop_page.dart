import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/asset_photo.dart';
import '../widgets/cart_button.dart';
import 'product_page.dart';
import '../widgets/pressable.dart';

enum _Sort { recommended, priceLow, priceHigh, name }

const _bg = Color(0xFFF8F5F0);
const _ink = Color(0xFF2B2622);
const _brown = Color(0xFF8A5A3C);
const _grey = Color(0xFF8B8580);
const _line = Color(0xFFE8E1D8);

const _serif = 'PlayfairDisplay';

TextStyle _serifStyle(double size, {double weight = 500, Color color = _ink}) =>
    TextStyle(
      fontFamily: _serif,
      fontSize: size,
      color: color,
      height: 1.2,
      fontVariations: [FontVariation('wght', weight)],
    );

/// "Shop all décor" screen: search, category chips, sort, filters, grid.
class ShopPage extends StatefulWidget {
  const ShopPage({
    super.key,
    this.products = sampleShopProducts,
    this.pageSize = 10,
  });

  final List<Product> products;

  /// How many products are shown before "Discover more pieces" is tapped.
  final int pageSize;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _search = TextEditingController();
  String _category = 'All';
  _Sort _sort = _Sort.recommended;
  late RangeValues _price = RangeValues(0, _maxPrice);
  late int _shown = widget.pageSize;
  final _favorites = <Product>{};

  double get _maxPrice => widget.products
      .map((p) => p.price)
      .fold<int>(0, (a, b) => a > b ? a : b)
      .toDouble();

  List<String> get _categories => [
    'All',
    ...{for (final p in widget.products) p.category},
  ];

  List<Product> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final list = widget.products.where((p) {
      if (_category != 'All' && p.category != _category) return false;
      if (p.price < _price.start || p.price > _price.end) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();
    switch (_sort) {
      case _Sort.recommended:
        break;
      case _Sort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.name:
        list.sort((a, b) => a.name.compareTo(b.name));
    }
    return list;
  }

  bool get _filtersActive => _price.start > 0 || _price.end < _maxPrice;

  /// Any change to what's listed starts again from the first page.
  void _refilter(VoidCallback change) => setState(() {
    change();
    _shown = widget.pageSize;
  });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    var temp = _price;
    final result = await showModalBottomSheet<RangeValues>(
      context: context,
      backgroundColor: _bg,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filters', style: _serifStyle(24)),
              const SizedBox(height: 20),
              Text(
                'Price: ${formatRupees(temp.start)} – ${formatRupees(temp.end)}',
              ),
              RangeSlider(
                values: temp,
                min: 0,
                max: _maxPrice,
                divisions: 50,
                activeColor: _brown,
                labels: RangeLabels(
                  formatRupees(temp.start),
                  formatRupees(temp.end),
                ),
                onChanged: (v) => setSheet(() => temp = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pop(ctx, RangeValues(0, _maxPrice)),
                        child: const Text('Reset'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Pressable(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: _brown),
                        onPressed: () => Navigator.pop(ctx, temp),
                        child: const Text('Apply'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null) _refilter(() => _price = result);
  }

  void _openProduct(Product p) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => ProductPage(product: p)));

  @override
  Widget build(BuildContext context) {
    final all = _filtered;
    final items = all.take(_shown).toList();
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _titleBar(context)),
            SliverToBoxAdapter(child: _searchField()),
            SliverToBoxAdapter(child: _chips()),
            SliverToBoxAdapter(child: _sortRow()),
            if (all.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('No products found')),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 12.0;
                    final cardW = (constraints.crossAxisExtent - gap) / 2;
                    final scale = MediaQuery.textScalerOf(context)
                        .scale(1)
                        .clamp(1, 1.4);
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: gap,
                        crossAxisSpacing: gap,
                        mainAxisExtent: cardW * 1.09 + 170 * scale,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _ProductCard(
                        product: items[i],
                        imageHeight: cardW * 1.09,
                        favorite: _favorites.contains(items[i]),
                        onFavorite: () => setState(() {
                          final p = items[i];
                          if (!_favorites.remove(p)) _favorites.add(p);
                        }),
                        onTap: () => _openProduct(items[i]),
                      ),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(child: _footer(items.length, all.length)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
    child: Row(
      children: [
        Pressable(
          child: IconButton(
            icon: const Icon(Icons.chevron_left, size: 30, color: _ink),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        Expanded(
          child: Text(
            'Shop all décor',
            textAlign: TextAlign.center,
            style: _serifStyle(28),
          ),
        ),
        const CartButton(),
      ],
    ),
  );

  Widget _searchField() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
    child: TextField(
      controller: _search,
      onChanged: (_) => _refilter(() {}),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search home décor, wall lights, pots...',
        hintStyle: const TextStyle(color: _grey, fontSize: 15),
        prefixIcon: const Icon(Icons.search, size: 24, color: _grey),
        suffixIcon: _search.text.isEmpty
            ? null
            : Pressable(
                child: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => _refilter(_search.clear),
                ),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        enabledBorder: _pill(Colors.transparent),
        focusedBorder: _pill(_brown),
      ),
    ),
  );

  OutlineInputBorder _pill(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(40),
    borderSide: BorderSide(color: c),
  );

  Widget _chips() => SizedBox(
    height: 48,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _categories.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final c = _categories[i];
        final selected = c == _category;
        return Pressable(
          pressedScale: 0.92,
          child: ChoiceChip(
            label: Text(c),
            selected: selected,
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: Colors.white,
            side: BorderSide(color: selected ? _brown : _line),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            labelStyle: TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
            onSelected: (_) => _refilter(() => _category = c),
          ),
        );
      },
    ),
  );

  static const _sortLabels = {
    _Sort.recommended: 'Recommended',
    _Sort.priceLow: 'Price: Low to High',
    _Sort.priceHigh: 'Price: High to Low',
    _Sort.name: 'Name A–Z',
  };

  Widget _sortRow() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
    child: Row(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _line),
            ),
            child: Row(
              children: [
                const Icon(Icons.swap_vert, size: 22, color: _ink),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<_Sort>(
                      value: _sort,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(16),
                      style: const TextStyle(color: _ink, fontSize: 14),
                      icon: const Icon(Icons.keyboard_arrow_down, color: _ink),
                      selectedItemBuilder: (_) => [
                        for (final s in _Sort.values)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Sort: ${_sortLabels[s]}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      items: [
                        for (final s in _Sort.values)
                          DropdownMenuItem(
                            value: s,
                            child: Text(_sortLabels[s]!),
                          ),
                      ],
                      onChanged: (v) => _refilter(() => _sort = v!),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Pressable(
            child: OutlinedButton.icon(
              onPressed: _openFilters,
              icon: Badge(
                isLabelVisible: _filtersActive,
                smallSize: 8,
                backgroundColor: _brown,
                child: const Icon(Icons.tune, size: 22),
              ),
              label: const Text('Filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                side: const BorderSide(color: _line),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _footer(int shown, int total) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 28, 16, 48),
    child: Column(
      children: [
        Text(
          "You've explored $shown of $total pieces",
          style: const TextStyle(color: _grey, fontSize: 14),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            width: 120,
            height: 3,
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : shown / total,
              color: _brown,
              backgroundColor: _line,
            ),
          ),
        ),
        if (shown < total) ...[
          const SizedBox(height: 24),
          Pressable(
            pressedScale: 0.97,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _shown += widget.pageSize),
              icon: const Icon(Icons.arrow_downward, size: 18),
              iconAlignment: IconAlignment.end,
              label: const Text('Discover more pieces'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _brown,
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: _brown),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.imageHeight,
    required this.favorite,
    required this.onFavorite,
    required this.onTap,
  });

  final Product product;
  final double imageHeight;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      pressedScale: 0.97,
      haptic: false,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AssetPhoto(
                      product.image,
                      cacheWidth: AssetPhoto.cardCacheWidth,
                    ),
                    if (product.badge != null)
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _bg.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            product.badge!,
                            style: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 0.6,
                              color: Color(0xFF6B635B),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Pressable(
                        pressedScale: 0.85,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onFavorite,
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: anim,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: child,
                                    ),
                                child: Icon(
                                  favorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  key: ValueKey(favorite),
                                  size: 19,
                                  color: _brown,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.category.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.6,
                        color: _brown,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Reserve two lines so subtitles and prices line up.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            2 *
                            20 *
                            1.2 *
                            MediaQuery.textScalerOf(context)
                                .scale(1)
                                .clamp(1, 1.4),
                      ),
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _serifStyle(20),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatRupees(product.price),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    if (product.oldPrice != null)
                      Text(
                        formatRupees(product.oldPrice!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: _grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

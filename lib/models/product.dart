/// A product in the shop.
///
/// Put your pictures in `assets/images/products/` and point [image] at them,
/// e.g. `assets/images/products/seated_ganapathy.png`. The product page's
/// extra photos are found by suffix: with `galleryCount: 4` it looks for
/// `seated_ganapathy_2.png`, `_3.png` and `_4.png` next to the main image.
/// A placeholder is shown until a file exists.
class Product {
  const Product({
    required this.id,
    this.arModel,
    required this.name,
    required this.category,
    required this.subtitle,
    required this.price,
    required this.image,
    this.oldPrice,
    this.badge,
    this.galleryCount = 1,
    this.highlight,
    this.series,
    this.edition,
    this.rating,
    this.collectors,
    this.recommend,
    this.description,
    this.hasAr = true,
  });

  /// Stable, unique key (lowercase snake_case, never changes once assigned).
  final String id;

  /// Name of this product's prefab in the Unity AR project (e.g. "Chair").
  /// Sent to Unity to choose which model to show.
  final String? arModel;

  /// Whether a 3D model exists for the "View in Room 3D" button. Set to false
  /// for products that don't have one yet.
  final bool hasAr;

  final String name;

  /// Used by the filter chips (e.g. "Teak pots"); shown uppercase on the card.
  final String category;

  /// Small grey line under the name (e.g. "Solid reclaimed teak").
  final String subtitle;

  /// Price in rupees.
  final int price;

  /// Struck-through original price, if the item is discounted.
  final int? oldPrice;

  /// Small tag on the list image, e.g. "NEW" or "BESTSELLER".
  final String? badge;

  /// Main image (also the first photo on the product page).
  final String image;

  /// Total photos on the product page, including [image].
  final int galleryCount;

  // ---- Product page ----

  /// Tag on the hero image, e.g. "100% SOLID RECLAIMED TEAK".
  final String? highlight;

  /// Collection line, e.g. "REXAR ATELIER · 04".
  final String? series;

  /// Limited-edition label, e.g. "Edition No. 42/100".
  final String? edition;

  final double? rating;
  final int? collectors;

  /// Percent of collectors who recommend it (0–100).
  final int? recommend;

  final String? description;

  /// All photos for the product page, main image first.
  List<String> get gallery {
    final dot = image.lastIndexOf('.');
    final base = image.substring(0, dot);
    final ext = image.substring(dot);
    return [image, for (var i = 2; i <= galleryCount; i++) '${base}_$i$ext'];
  }
}

/// Formats rupees with thousands separators: 3499 -> "₹3,499".
String formatRupees(num amount) {
  final digits = amount.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '₹$buf';
}

// Edit this list. Prices, edition numbers, ratings and descriptions are
// placeholder copy; replace them with your real details.
const sampleShopProducts = <Product>[
  Product(
    id: 'sapling_planter',
    arModel: 'WoodPot',
    name: 'Little Sapling Planter',
    category: 'Planters',
    subtitle: 'Hand-painted resin · bark texture',
    price: 799,
    badge: 'BESTSELLER',
    image: 'assets/images/products/sapling_planter.png',
    highlight: 'HAND-PAINTED RESIN',
    series: 'REXAR ATELIER · 01',
    edition: 'Edition No. 120/300',
    rating: 4.9,
    collectors: 342,
    recommend: 98,
    description:
        'A smiling little tree-spirit planter with finely detailed bark, '
        'ready for a small plant, succulents or a handful of pens.',
  ),
  Product(
    id: 'crescent_moon_planter',
    arModel: 'FlowerPot',
    name: 'Crescent Moon Planter',
    category: 'Planters',
    subtitle: 'Cast cement · carved stars & clouds',
    price: 1850,
    badge: 'NEW',
    image: 'assets/images/products/crescent_moon_planter.png',
    highlight: 'CAST CEMENT · HAND-FINISHED',
    series: 'REXAR ATELIER · 02',
    edition: 'Edition No. 40/150',
    rating: 4.8,
    collectors: 96,
    recommend: 97,
    description:
        'A crescent moon with relief-carved stars and drifting clouds, '
        'cradling a small plant on a shelf or table.',
  ),
  Product(
    id: 'walnut_curve_armchair',
    arModel: 'Chair',
    name: 'Walnut Curve Armchair',
    category: 'Furniture',
    subtitle: 'Solid walnut · cream bouclé seat',
    price: 28500,
    image: 'assets/images/products/walnut_curve_armchair.png',
    highlight: 'SOLID WALNUT FRAME',
    series: 'REXAR ATELIER · 03',
    edition: 'Edition No. 12/40',
    rating: 4.9,
    collectors: 27,
    recommend: 100,
    description:
        'One flowing walnut ribbon forms the legs, arms and back of this '
        'cantilever armchair, softened by a cream upholstered seat.',
  ),
  Product(
    id: 'meditating_buddha',
    arModel: 'Buddha',
    name: 'Meditating Buddha',
    category: 'Sacred spaces',
    subtitle: 'Matte black · gold & copper detail',
    price: 3299,
    image: 'assets/images/products/meditating_buddha.png',
    highlight: 'HAND-PAINTED GOLD DETAIL',
    series: 'REXAR ATELIER · 04',
    edition: 'Edition No. 75/200',
    rating: 4.9,
    collectors: 188,
    recommend: 99,
    description:
        'A serene seated Buddha in matte black with patterned robes, '
        'gilded trim and mirror-work, on a studded base.',
  ),
  Product(
    id: 'lunar_floor_lamp',
    arModel: 'Lunar',
    name: 'Lunar Dancer Floor Lamp',
    category: 'Lighting',
    subtitle: 'Sculpted metal · moon globe',
    price: 12400,
    badge: 'NEW',
    image: 'assets/images/products/lunar_floor_lamp.png',
    highlight: 'SCULPTURAL FLOOR LAMP',
    series: 'REXAR ATELIER · 05',
    edition: 'Edition No. 18/60',
    rating: 4.8,
    collectors: 41,
    recommend: 97,
    description:
        'An abstract figure lifts a softly glowing moon globe, with a '
        'gold-lined silhouette that works as sculpture even when unlit.',
  ),
  Product(
    id: 'ginkgo_console_table',
    arModel: 'DecorStand',
    name: 'Ginkgo Console Table',
    category: 'Furniture',
    subtitle: 'Solid walnut · carved ginkgo leaf',
    price: 32000,
    image: 'assets/images/products/ginkgo_console_table.png',
    highlight: 'HAND-CARVED WALNUT',
    series: 'REXAR ATELIER · 06',
    edition: 'Edition No. 9/30',
    rating: 5.0,
    collectors: 19,
    recommend: 100,
    description:
        'A carved ginkgo leaf rests inside a crescent base and holds up a '
        'slim walnut top, an entryway piece that doubles as art.',
  ),
  Product(
    id: 'lotus_tiffany_sconce',
    arModel: 'WallPinkLight',
    name: 'Lotus Tiffany Sconce',
    category: 'Lighting',
    subtitle: 'Stained glass · antique brass',
    price: 3850,
    image: 'assets/images/products/lotus_tiffany_sconce.png',
    highlight: 'STAINED GLASS & BRASS',
    series: 'REXAR ATELIER · 07',
    edition: 'Edition No. 33/100',
    rating: 4.7,
    collectors: 64,
    recommend: 95,
    description:
        'A blush-pink stained glass shade shaped like an opening lotus, '
        'on an ornate antique brass arm.',
  ),
  Product(
    id: 'blossom_wall_clock',
    arModel: 'ClockWhite',
    name: 'Blossom Wall Clock',
    category: 'Wall decor',
    subtitle: 'Sculpted flower · wood & slate',
    price: 2650,
    image: 'assets/images/products/blossom_wall_clock.png',
    highlight: 'SCULPTED RELIEF DIAL',
    series: 'REXAR ATELIER · 08',
    edition: 'Edition No. 52/150',
    rating: 4.6,
    collectors: 79,
    recommend: 94,
    description:
        'A white sculpted blossom sits over a wood-grain disc and a black '
        'stone shape, keeping time silently.',
  ),
  Product(
    id: 'folk_musicians_set',
    arModel: 'TableDecor',
    name: 'Folk Musicians, Set of 3',
    category: 'Figurines',
    subtitle: 'Hand-painted · gold-tone limbs',
    price: 2999,
    badge: 'BESTSELLER',
    image: 'assets/images/products/folk_musicians_set.png',
    highlight: 'HAND-PAINTED SET OF 3',
    series: 'REXAR ATELIER · 09',
    edition: 'Edition No. 90/250',
    rating: 4.8,
    collectors: 156,
    recommend: 97,
    description:
        'Three painted folk musicians with a drum, a staff and a basket, '
        'in bright dotted costumes on decorated bases.',
  ),
  Product(
    id: 'ganesha_veena',
    arModel: 'Ganapathi',
    name: 'Ganesha Veena',
    category: 'Sacred spaces',
    subtitle: 'Brass · inlaid stone mosaic',
    price: 8900,
    image: 'assets/images/products/ganesha_veena.png',
    highlight: 'BRASS WITH STONE INLAY',
    series: 'REXAR ATELIER · 10',
    edition: 'Edition No. 21/80',
    rating: 4.9,
    collectors: 73,
    recommend: 99,
    description:
        'A brass Ganesha rests his head on a veena, its body and neck '
        'inlaid with red, blue and green stone mosaic.',
  ),
];

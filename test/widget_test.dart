import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rexar/main.dart';
import 'package:rexar/models/product.dart';
import 'package:rexar/pages/product_page.dart';
import 'package:rexar/pages/shop_page.dart';
import 'package:rexar/state/cart.dart';
import 'package:rexar/widgets/asset_photo.dart';

void main() {
  testWidgets('Splash leads to shop; search, chips and favourites work',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 4000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const RexarApp());
    expect(find.byKey(const Key('splash-image')), findsOneWidget); // splash

    // Let the splash animate, hold, and fade into the shop screen.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.text('Shop all décor'), findsOneWidget);
    expect(find.text('Ganesha Veena'), findsOneWidget);
    expect(find.text('₹8,900'), findsOneWidget);

    // Category chip
    await tester.tap(find.widgetWithText(ChoiceChip, 'Lighting'));
    await tester.pumpAndSettle();
    expect(find.text('Lunar Dancer Floor Lamp'), findsOneWidget);
    expect(find.text('Ganesha Veena'), findsNothing);

    // Search
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No products found'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ganesha');
    await tester.pumpAndSettle();
    expect(find.text('Ganesha Veena'), findsOneWidget);

    // Favourite toggles the heart
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    // Tapping the card opens its product page
    await tester.tap(find.text('Ganesha Veena'));
    await tester.pumpAndSettle();
    expect(find.text('REXAR ATELIER · 10'), findsOneWidget);
    expect(find.text('Edition No. 21/80'), findsOneWidget);
    expect(find.text('(73 collectors)'), findsOneWidget);
    expect(find.text('Buy Now  ₹8,900'), findsOneWidget);

    // Quantity stepper updates the Buy Now total
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Buy Now  ₹17,800'), findsOneWidget);

    // Add puts the quantity in the cart badge
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(find.text('2'), findsWidgets);
    expect(Cart.count.value, 2);

    // Tapping the cart icon opens the cart with the item, and quantity edits
    // flow back to the badge
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Your cart'), findsOneWidget);
    expect(Cart.lines.value.single.quantity, 2);
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(Cart.count.value, 3);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Back returns to the list
    await tester.tap(find.byIcon(Icons.chevron_left).first);
    await tester.pumpAndSettle();
    expect(find.text('Shop all décor'), findsOneWidget);
  });

  testWidgets('Product page switches hero photo via thumbnails',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 1800);
    addTearDown(tester.view.reset);

    const product = Product(
      id: 'gallery_test',
      name: 'Gallery Test',
      category: 'Test',
      subtitle: 'Test',
      price: 100,
      image: 'assets/images/products/sapling_planter.png',
      galleryCount: 4,
      highlight: 'TEST HIGHLIGHT',
    );
    await tester.pumpWidget(const MaterialApp(
      home: ProductPage(product: product),
    ));
    expect(find.byType(AssetPhoto), findsNWidgets(5)); // hero + 4 thumbs
    expect(find.text('TEST HIGHLIGHT'), findsOneWidget);
    expect(find.text('View in Room 3D'), findsOneWidget);

    await tester.tap(find.byType(AssetPhoto).at(3));
    await tester.pumpAndSettle();
    expect(
        tester.widgetList<AssetPhoto>(find.byType(AssetPhoto)).first.path,
        product.gallery[2]);
  });

  testWidgets('Discover more pieces loads the next page', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 4000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: ShopPage(products: sampleShopProducts, pageSize: 4),
    ));
    expect(find.text("You've explored 4 of 10 pieces"), findsOneWidget);

    await tester.ensureVisible(find.text('Discover more pieces'));
    await tester.tap(find.text('Discover more pieces'));
    await tester.pumpAndSettle();
    expect(find.text("You've explored 8 of 10 pieces"), findsOneWidget);

    await tester.ensureVisible(find.text('Discover more pieces'));
    await tester.tap(find.text('Discover more pieces'));
    await tester.pumpAndSettle();
    expect(find.text("You've explored 10 of 10 pieces"), findsOneWidget);
    expect(find.text('Discover more pieces'), findsNothing);
  });
}

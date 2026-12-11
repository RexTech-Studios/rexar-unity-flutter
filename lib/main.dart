import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import 'models/product.dart';
import 'pages/shop_page.dart';
import 'pages/splash_page.dart';
import 'widgets/asset_photo.dart';

void main() => runApp(const RexarApp());

class RexarApp extends StatelessWidget {
  const RexarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rexar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF8A5A3C),
        scaffoldBackgroundColor: const Color(0xFFF8F5F0),
        useMaterial3: true,
        // Soft, modern touch feedback and smooth page-to-page motion.
        splashFactory: InkSparkle.splashFactory,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: SplashPage(
        next: const ShopPage(),
        // Decode the first page of shop photos while the splash is showing,
        // so the transition doesn't compete with image decoding.
        precache: [
          for (final p in sampleShopProducts.take(10))
            AssetPhoto.provider(p.image, cacheWidth: AssetPhoto.cardCacheWidth),
        ],
      ),
    );
  }
}

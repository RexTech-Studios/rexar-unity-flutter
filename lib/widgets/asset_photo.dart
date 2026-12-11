import 'package:flutter/material.dart';

/// An asset image that shows a soft placeholder until the file exists.
///
/// Pass [cacheWidth] (in physical pixels) for thumbnails so large source
/// images are decoded at the size they're drawn instead of full resolution.
class AssetPhoto extends StatelessWidget {
  const AssetPhoto(this.path, {super.key, this.iconSize = 44, this.cacheWidth});

  final String path;
  final double iconSize;
  final int? cacheWidth;

  /// Width used for shop-grid cards (~190dp wide at up to 3x density).
  static const cardCacheWidth = 600;

  /// The provider [AssetPhoto] uses, so it can be pre-cached with the same
  /// cache key (e.g. during the splash screen).
  static ImageProvider provider(String path, {int? cacheWidth}) =>
      ResizeImage.resizeIfNeeded(cacheWidth, null, AssetImage(path));

  @override
  Widget build(BuildContext context) {
    return Image(
      image: provider(path, cacheWidth: cacheWidth),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFEFE8DE),
        child: Icon(
          Icons.image_outlined,
          size: iconSize,
          color: const Color(0xFFC4B8A8),
        ),
      ),
    );
  }
}

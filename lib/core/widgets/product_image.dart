import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Renders a product's real photo when `imageUrl` is set, falling back to
/// its category emoji (and to a shopping-bag icon on load failure).
class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final String emoji;
  final double? emojiFontSize;
  final BorderRadius? borderRadius;

  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.emoji,
    this.emojiFontSize,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.zero;

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return _EmojiFallback(emoji: emoji, fontSize: emojiFontSize);
    }

    return ClipRRect(
      borderRadius: radius,
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) =>
            _EmojiFallback(emoji: emoji, fontSize: emojiFontSize),
        errorWidget: (context, url, error) =>
            _EmojiFallback(emoji: emoji, fontSize: emojiFontSize),
      ),
    );
  }
}

class _EmojiFallback extends StatelessWidget {
  final String emoji;
  final double? fontSize;

  const _EmojiFallback({required this.emoji, this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(emoji, style: TextStyle(fontSize: fontSize ?? 32)),
    );
  }
}

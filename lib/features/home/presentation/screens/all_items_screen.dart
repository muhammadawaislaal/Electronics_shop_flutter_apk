import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/features/home/presentation/providers/favorites_provider.dart';
import 'package:groccery/features/home/presentation/screens/product_details_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// All Items Screen - Displays every active product, real data from
/// Supabase, in a GridView with pastel backgrounds.
class AllItemsScreen extends StatefulWidget {
  final String title;

  const AllItemsScreen({super.key, required this.title});

  @override
  State<AllItemsScreen> createState() => _AllItemsScreenState();
}

class _AllItemsScreenState extends State<AllItemsScreen> {
  final ProductRepository _productRepository = ProductRepository();
  late Future<List<Map<String, dynamic>>> _productsFuture;

  // Pastel color palette matching Categories screen - static const
  static const List<Color> _pastelColors = [
    Color(0xFFE8F5E9), // Light green
    Color(0xFFFFF3E0), // Light orange
    Color(0xFFE3F2FD), // Light blue
    Color(0xFFFCE4EC), // Light pink
    Color(0xFFFFF9C4), // Light yellow
    Color(0xFFE1F5FE), // Light cyan
    Color(0xFFF3E5F5), // Light purple
    Color(0xFFFFEBEE), // Light red
    Color(0xFFE0F2F1), // Light teal
  ];

  @override
  void initState() {
    super.initState();
    _productsFuture = _loadProducts();
  }

  Future<List<Map<String, dynamic>>> _loadProducts() async {
    final products = await _productRepository.fetchActiveProducts();
    return products.map((p) => p.toLegacyDisplayMap()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(context),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('No products available yet.'));
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
                childAspectRatio: 0.75,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return _buildProductCard(context, products[index], index);
              },
            ),
          );
        },
      ),
    );
  }

  /// Builds the app bar with back button
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return CustomAppBar(title: widget.title, showBackButton: true);
  }

  /// Builds a single product card with pastel background
  Widget _buildProductCard(
    BuildContext context,
    Map<String, dynamic> product,
    int index,
  ) {
    final backgroundColor = _pastelColors[index % _pastelColors.length];
    final favorites = context.watch<FavoritesProvider>();
    final isFavorite = favorites.isFavorite(product['name'] as String);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: ProductImage(
                    imageUrl: product['imageUrl'] as String?,
                    emoji: product['emoji'] as String,
                    emojiFontSize: 60,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppDecorations.radiusLarge),
                      topRight: Radius.circular(AppDecorations.radiusLarge),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product['name'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontFamily: 'Poppins',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product['price'] as String,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2ECC71),
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(
                    isFavorite ? Iconsax.heart : Iconsax.heart_copy,
                    color: const Color(0xFF2ECC71),
                    size: 20,
                  ),
                  onPressed: () {
                    context.read<FavoritesProvider>().toggleFavorite(
                      product['name'] as String,
                    );
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

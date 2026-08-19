import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/providers/favorites_provider.dart';
import 'package:groccery/features/home/presentation/screens/product_details_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Category Items Screen - Shows real, active products for a category,
/// fetched from Supabase.
class CategoryItemsScreen extends StatefulWidget {
  final String categoryName;
  final String categoryIcon;

  const CategoryItemsScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
  });

  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  final ProductRepository _productRepository = ProductRepository();
  late Future<List<Map<String, dynamic>>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _loadProducts();
  }

  Future<List<Map<String, dynamic>>> _loadProducts() async {
    final products = await _productRepository.fetchByCategory(
      widget.categoryName,
    );
    return products.map((p) => p.toLegacyDisplayMap()).toList();
  }

  void _addToCart(BuildContext context, Map<String, dynamic> product) {
    final productId = product['id'] as String?;
    if (productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This demo item cannot be ordered.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    context.read<CartProvider>().addItem({
      'id': productId,
      'name': product['name'],
      'description': product['description'],
      'price': (product['priceValue'] as num?)?.toDouble() ?? 0.0,
      'emoji': product['emoji'],
      'imageUrl': product['imageUrl'],
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['name']} added to cart'),
        backgroundColor: const Color(0xFF2ECC71),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        title: 'Fresh ${widget.categoryName}',
        showBackButton: true,
      ),
      body: Column(
        children: [
          _buildCategoryHeader(),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = snapshot.data ?? [];
                if (products.isEmpty) {
                  return Center(
                    child: Text(
                      'No ${widget.categoryName.toLowerCase()} available yet.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }
                return _buildProductsGrid(products);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the category header with icon and description
  Widget _buildCategoryHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
            ),
            child: Center(
              child: Text(
                widget.categoryIcon,
                style: const TextStyle(fontSize: 30),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fresh ${widget.categoryName}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Premium quality ${widget.categoryName.toLowerCase()} delivered fresh to your door',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the products grid
  Widget _buildProductsGrid(List<Map<String, dynamic>> products) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.lg,
        mainAxisSpacing: AppSpacing.lg,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _buildProductCard(products[index]);
      },
    );
  }

  /// Builds individual product card
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Builder(
      builder: (context) {
        final favorites = context.watch<FavoritesProvider>();
        final isFavorite = favorites.isFavorite(product['name'] as String);

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailsScreen(product: product),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Hero(
                          tag: 'product_${product['name']}_category',
                          child: ProductImage(
                            imageUrl: product['imageUrl'] as String?,
                            emoji: product['emoji'] as String,
                            emojiFontSize: 60,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(
                                AppDecorations.radiusLarge,
                              ),
                              topRight: Radius.circular(
                                AppDecorations.radiusLarge,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2ECC71),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Iconsax.star_copy,
                                color: Colors.white,
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                product['rating'].toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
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
                              isFavorite
                                  ? Iconsax.heart_copy
                                  : Iconsax.heart,
                              color: const Color(0xFF2ECC71),
                              size: 16,
                            ),
                            onPressed: () {
                              context.read<FavoritesProvider>().toggleFavorite(
                                product['name'] as String,
                              );
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          product['name'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                            fontFamily: 'Poppins',
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              product['price'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2ECC71),
                                fontFamily: 'Poppins',
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _addToCart(context, product),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2ECC71),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Iconsax.add,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

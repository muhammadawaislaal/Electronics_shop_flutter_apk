import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/core/widgets/product_name_label.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/providers/favorites_provider.dart';
import 'package:groccery/features/home/presentation/screens/product_details_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Search Results Screen - Shows filtered products based on search query
/// Features: Search results grid, empty state, product navigation
class SearchResultsScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultsScreen({super.key, required this.searchQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final ProductRepository _productRepository = ProductRepository();
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    final products = await _productRepository.searchProducts(
      widget.searchQuery,
    );
    if (!mounted) return;
    setState(() {
      _results = products.map((p) => p.toLegacyDisplayMap()).toList();
      _isLoading = false;
    });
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
      'nameUrdu': product['nameUrdu'],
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
      appBar: CustomAppBar(title: 'Search Results', showBackButton: true),
      body: Column(
        children: [
          // Search Header
          _buildSearchHeader(_results.length),

          // Results or Empty State
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : (_results.isEmpty
                      ? _buildEmptyState()
                      : _buildSearchResults(_results)),
          ),
        ],
      ),
    );
  }

  /// Builds the search header with query and results count
  Widget _buildSearchHeader(int resultsCount) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF2C3E50),
                fontFamily: 'Poppins',
              ),
              children: [
                const TextSpan(
                  text: 'Found ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: '$resultsCount result${resultsCount != 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2ECC71),
                  ),
                ),
                const TextSpan(
                  text: ' for ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '"${widget.searchQuery}"',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the search results grid
  Widget _buildSearchResults(List<Map<String, dynamic>> results) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.lg,
        mainAxisSpacing: AppSpacing.lg,
        childAspectRatio: 0.75,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        return _buildProductCard(results[index]);
      },
    );
  }

  /// Builds individual product card
  Widget _buildProductCard(Map<String, dynamic> product) {
    return Builder(
      builder: (context) => InkWell(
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
              // Product Image Area
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AppDecorations.radiusLarge),
                      topRight: Radius.circular(AppDecorations.radiusLarge),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Product Image
                      Positioned.fill(
                        child: Hero(
                          tag: 'search_product_${product['name']}',
                          child: ProductImage(
                            imageUrl: product['imageUrl'] as String?,
                            emoji: product['emoji'],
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

                      // Rating Badge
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

                      // Favorite Button
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Consumer<FavoritesProvider>(
                          builder: (context, favorites, _) {
                            final isFavorite = favorites.isFavorite(
                              product['name'] as String,
                            );
                            return GestureDetector(
                              onTap: () => favorites.toggleFavorite(
                                product['name'] as String,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  isFavorite
                                      ? Iconsax.heart_copy
                                      : Iconsax.heart,
                                  color: const Color(0xFF2ECC71),
                                  size: 16,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Product Details
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      ProductNameLabel(
                        name: product['name'],
                        nameUrdu: product['nameUrdu'] as String?,
                        nameStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                          fontFamily: 'Poppins',
                        ),
                        urduStyle: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF2C3E50),
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),

                      // Product Description
                      Text(
                        product['description'],
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const Spacer(),

                      // Price and Add Button Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price Column
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (product['oldPrice'] != null)
                                Text(
                                  product['oldPrice'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[500],
                                    decoration: TextDecoration.lineThrough,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              Text(
                                product['price'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2ECC71),
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),

                          // Add Button
                          GestureDetector(
                            onTap: () => _addToCart(context, product),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2ECC71),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF2ECC71,
                                    ).withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Iconsax.add,
                                color: Colors.white,
                                size: 16,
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
      ),
    );
  }

  /// Builds empty state when no results found
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(Iconsax.search_normal, size: 60, color: Colors.grey[500]),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Text(
            'No Items Found',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We couldn\'t find any products matching\n"${widget.searchQuery}"',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontFamily: 'Poppins',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'Try searching for:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['Fruits', 'Vegetables', 'Dairy', 'Beverages', 'Bakery']
                .map(
                  (suggestion) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      suggestion,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2ECC71),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

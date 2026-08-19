import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/core/widgets/product_name_label.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/providers/favorites_provider.dart';
import 'package:groccery/features/home/presentation/screens/cart_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Modern Product Details Screen
/// Accepts product data Map and displays with premium UI
class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          // Top Half - Product Image
          _buildProductImageSection(),

          // Bottom Half - Product Details
          _buildProductDetailsSection(),
        ],
      ),
    );
  }

  /// Builds the top half with product image
  Widget _buildProductImageSection() {
    return Expanded(
      flex: 1,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFF0F0F0), // Light background
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Back button
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF2ECC71),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // Favorite button
              Positioned(
                top: 16,
                right: 16,
                child: Consumer<FavoritesProvider>(
                  builder: (context, favorites, _) {
                    final isFavorite = favorites.isFavorite(
                      widget.product['name'] as String,
                    );
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(
                          isFavorite ? Iconsax.heart : Iconsax.heart_copy,
                          color: const Color(0xFF2ECC71),
                        ),
                        onPressed: () => favorites.toggleFavorite(
                          widget.product['name'] as String,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Product Image (centered)
              Positioned.fill(
                child: Hero(
                  tag: 'product_${widget.product['name']}',
                  child: ProductImage(
                    imageUrl: widget.product['imageUrl'] as String?,
                    emoji: widget.product['emoji'] ?? '🛒',
                    emojiFontSize: 120,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the bottom half with product details
  Widget _buildProductDetailsSection() {
    return Expanded(
      flex: 1,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Name (Bold, Large)
              ProductNameLabel(
                name: widget.product['name'] ?? 'Product Name',
                nameUrdu: widget.product['nameUrdu'] as String?,
                nameStyle: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
                urduStyle: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 16),

              // Price (Green, Bold)
              Row(
                children: [
                  if (widget.product['oldPrice'] != null) ...[
                    Text(
                      widget.product['oldPrice'],
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF95A5A6),
                        decoration: TextDecoration.lineThrough,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    widget.product['newPrice'] ??
                        widget.product['price'] ??
                        'Rs. 0.00',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2ECC71),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Quantity Selector (centered)
              Center(child: _buildQuantitySelector()),

              const SizedBox(height: 24),

              // Description
              Text(
                'Description',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.product['description'] ??
                    'Fresh and high-quality product delivered straight to your doorstep. Perfect for your daily needs with premium taste and nutrition.',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF7F8C8D),
                  height: 1.5,
                  fontFamily: 'Poppins',
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const Spacer(),

              // Add to Cart Button (large, at bottom)
              _buildAddToCartButton(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the quantity selector with - 1 + layout
  Widget _buildQuantitySelector() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Minus button
          _buildQuantityButton(
            icon: Iconsax.minus,
            onPressed: () {
              if (_quantity > 1) {
                setState(() {
                  _quantity--;
                });
              }
            },
          ),

          // Quantity display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Text(
              '$_quantity',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
                fontFamily: 'Poppins',
              ),
            ),
          ),

          // Plus button
          _buildQuantityButton(
            icon: Iconsax.add,
            onPressed: () {
              setState(() {
                _quantity++;
              });
            },
          ),
        ],
      ),
    );
  }

  /// Builds individual quantity button
  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF2ECC71),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
      ),
    );
  }

  /// Builds the large Add to Cart button
  Widget _buildAddToCartButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final productId = widget.product['id'] as String?;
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
              'name': widget.product['name'],
              'nameUrdu': widget.product['nameUrdu'],
              'description': widget.product['description'],
              'price':
                  (widget.product['priceValue'] as num?)?.toDouble() ?? 0.0,
              'emoji': widget.product['emoji'] ?? '🛒',
              'imageUrl': widget.product['imageUrl'],
            }, quantity: _quantity);

            // Show confirmation SnackBar
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Added $_quantity ${widget.product['name']} to cart',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                backgroundColor: const Color(0xFF2ECC71),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                duration: const Duration(seconds: 2),
                action: SnackBarAction(
                  label: 'View Cart',
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  },
                ),
              ),
            );

            // Navigate to Cart Screen after a short delay
            Future.delayed(const Duration(milliseconds: 500), () {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: const Center(
            child: Text(
              'Add to Cart',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

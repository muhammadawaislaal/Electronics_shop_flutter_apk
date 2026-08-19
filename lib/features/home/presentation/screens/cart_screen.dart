import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/core/widgets/product_name_label.dart';

import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/screens/checkout_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Premium Cart Screen with complete purchase flow
/// Features: Item management, quantity controls, pricing breakdown, checkout navigation
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  /// Removes an item from the cart with undo functionality
  void _removeItem(int index, Map<String, dynamic> item) {
    final cartProvider = context.read<CartProvider>();
    final removedItem = Map<String, dynamic>.from(item);
    final removedQuantity = removedItem['quantity'] as int;
    cartProvider.removeItem(index);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['name']} removed from cart'),
        backgroundColor: const Color(0xFF2ECC71),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            cartProvider.addItem(removedItem, quantity: removedQuantity);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = context.watch<CartProvider>().cartItems;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF2ECC71),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Padding(
          padding: const EdgeInsets.only(
            bottom: 70,
          ), // Prevent content overlap with curved nav
          child: cartItems.isEmpty
              ? _buildEmptyCart()
              : _buildCartContent(cartItems),
        ),
      ),
    );
  }

  /// Builds the cart header with green background
  Widget _buildCartHeader(int itemCount) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'My Cart',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$itemCount items',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the main cart content
  Widget _buildCartContent(List<Map<String, dynamic>> cartItems) {
    return Column(
      children: [
        // Cart Header
        _buildCartHeader(cartItems.length),

        // Cart Items List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 10, bottom: 20),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              return _buildModernCartItem(cartItems[index], index);
            },
          ),
        ),

        // Fixed Bottom Container with Pricing and Checkout
        _buildBottomContainer(cartItems),
      ],
    );
  }

  /// Builds modern cart item with clean layout
  Widget _buildModernCartItem(Map<String, dynamic> item, int index) {
    return Dismissible(
      key: Key(item['id']),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFE74C3C),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.trash, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              'Remove',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
      onDismissed: (direction) {
        _removeItem(index, item);
      },
      child: Container(
        // Main Container Styling
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left (Image) - 60x60 Container
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ProductImage(
                imageUrl: item['imageUrl'] as String?,
                emoji: item['emoji'],
                emojiFontSize: 28,
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            const SizedBox(width: 12),

            // Middle (Details) - Expanded Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name (Bold, Size 16)
                  ProductNameLabel(
                    name: item['name'],
                    nameUrdu: item['nameUrdu'] as String?,
                    nameStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                      fontFamily: 'Poppins',
                    ),
                    urduStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF2C3E50),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Category/Description (Grey, Size 12)
                  Text(
                    (item['description'] as String?) ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontFamily: 'Poppins',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Price (Green, Bold, Size 16)
                  Text(
                    'Rs. ${(item['price'] * item['quantity']).toStringAsFixed(2)}',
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

            const SizedBox(width: 12),

            // Right (Actions) - Column aligned to End
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Top Element: Delete Icon (Red color, IconSize 20)
                InkWell(
                  onTap: () => _removeItem(index, item),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(
                      Iconsax.trash,
                      color: Colors.red,
                      size: 20,
                    ),
                  ),
                ),

                // Spacer to separate icons
                const SizedBox(height: 10),

                // Bottom Element: Quantity Row Container
                _buildModernQuantityCounter(item, index),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds modern quantity counter with light green capsule design
  Widget _buildModernQuantityCounter(Map<String, dynamic> item, int index) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(
          0xFF2ECC71,
        ).withValues(alpha: 0.1), // Light green background
        borderRadius: BorderRadius.circular(20), // Capsule shape
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Minus Icon (Small)
          InkWell(
            onTap: () => context.read<CartProvider>().decreaseQuantity(index),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(
                Iconsax.minus,
                color: Color(0xFF2ECC71),
                size: 16,
              ),
            ),
          ),

          // Quantity Text
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${item['quantity']}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2ECC71),
                fontFamily: 'Poppins',
              ),
            ),
          ),

          // Plus Icon (Small)
          InkWell(
            onTap: () => context.read<CartProvider>().increaseQuantity(index),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(
                Iconsax.add,
                color: Color(0xFF2ECC71),
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the fixed bottom container with pricing and checkout
  Widget _buildBottomContainer(List<Map<String, dynamic>> cartItems) {
    final cartProvider = context.watch<CartProvider>();
    final subtotal = cartProvider.subtotal;
    const deliveryFee = CartProvider.deliveryFee;
    final total = cartProvider.totalPrice;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pricing Breakdown
            _buildPricingRow('Subtotal', subtotal),
            const SizedBox(height: 8),
            _buildPricingRow('Delivery Fee', deliveryFee),
            const SizedBox(height: 16),
            Container(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 16),
            _buildPricingRow('Total', total, isTotal: true),

            const SizedBox(height: AppSpacing.xxl),

            // Proceed to Checkout Button
            _buildCheckoutButton(cartItems, subtotal, deliveryFee, total),
          ],
        ),
      ),
    );
  }

  /// Builds pricing row
  Widget _buildPricingRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? const Color(0xFF2C3E50) : Colors.grey[600],
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          'Rs. ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? const Color(0xFF2ECC71) : const Color(0xFF2C3E50),
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  /// Builds the checkout button
  Widget _buildCheckoutButton(
    List<Map<String, dynamic>> cartItems,
    double subtotal,
    double deliveryFee,
    double total,
  ) {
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CheckoutScreen(
                  cartItems: cartItems,
                  subtotal: subtotal,
                  deliveryFee: deliveryFee,
                  total: total,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: const Center(
            child: Text(
              'Proceed to Checkout',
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

  /// Builds empty cart state
  Widget _buildEmptyCart() {
    return Column(
      children: [
        // Cart Header (same as filled cart)
        _buildCartHeader(0),

        // Empty state content
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.shopping_cart,
                    size: 60,
                    color: Color(0xFF2ECC71),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const Text(
                  'Your Cart is Empty',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Add some delicious items to your cart\nand start shopping!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxxl),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Start Shopping',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

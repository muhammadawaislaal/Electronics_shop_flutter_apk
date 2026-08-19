import 'package:flutter/material.dart';

/// CartProvider - Manages shopping cart state
/// Handles adding, removing, and updating cart items
///
/// Usage:
/// ```dart
/// // Get provider instance
/// final cartProvider = Provider.of<CartProvider>(context);
///
/// // Add item to cart
/// cartProvider.addItem(product);
///
/// // Get cart count
/// int count = cartProvider.itemCount;
/// ```
class CartProvider extends ChangeNotifier {
  // Private list to store cart items
  final List<Map<String, dynamic>> _cartItems = [];

  /// Getter to access cart items (read-only)
  /// Returns a copy of the cart items list
  List<Map<String, dynamic>> get cartItems => List.unmodifiable(_cartItems);

  /// Get total number of items in cart
  int get itemCount => _cartItems.length;

  /// Get total quantity of all items
  int get totalQuantity {
    return _cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));
  }

  /// Calculate subtotal of all items
  double get subtotal {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + (item['price'] * item['quantity']),
    );
  }

  /// Flat delivery fee added on top of the subtotal.
  static const double deliveryFee = 2.25;

  /// Calculate total price including delivery fee
  double get totalPrice => subtotal + deliveryFee;

  /// Add item to cart
  /// If item already exists (same product id), increase quantity
  ///
  /// [item] - Map containing product details (id, name, price, emoji, etc.)
  /// [quantity] - How many to add (defaults to 1)
  void addItem(Map<String, dynamic> item, {int quantity = 1}) {
    // Check if item already exists in cart (by product id)
    final existingIndex = _cartItems.indexWhere(
      (cartItem) => cartItem['id'] == item['id'],
    );

    if (existingIndex >= 0) {
      // Item exists, increase quantity
      _cartItems[existingIndex]['quantity'] += quantity;
    } else {
      // New item, add to cart with the requested quantity
      _cartItems.add({...item, 'quantity': quantity});
    }

    // Notify listeners to rebuild UI
    notifyListeners();
  }

  /// Remove item from cart by index
  ///
  /// [index] - Index of item to remove
  void removeItem(int index) {
    if (index >= 0 && index < _cartItems.length) {
      _cartItems.removeAt(index);
      notifyListeners();
    }
  }

  /// Update quantity of item at given index
  ///
  /// [index] - Index of item to update
  /// [quantity] - New quantity (must be > 0)
  void updateQuantity(int index, int quantity) {
    if (index >= 0 && index < _cartItems.length && quantity > 0) {
      _cartItems[index]['quantity'] = quantity;
      notifyListeners();
    }
  }

  /// Increase quantity of item by 1
  ///
  /// [index] - Index of item to increase
  void increaseQuantity(int index) {
    if (index >= 0 && index < _cartItems.length) {
      _cartItems[index]['quantity']++;
      notifyListeners();
    }
  }

  /// Decrease quantity of item by 1
  /// If quantity becomes 0, remove item from cart
  ///
  /// [index] - Index of item to decrease
  void decreaseQuantity(int index) {
    if (index >= 0 && index < _cartItems.length) {
      if (_cartItems[index]['quantity'] > 1) {
        _cartItems[index]['quantity']--;
      } else {
        // Remove item if quantity becomes 0
        _cartItems.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Clear all items from cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  /// Check if cart is empty
  bool get isEmpty => _cartItems.isEmpty;

  /// Check if cart has items
  bool get isNotEmpty => _cartItems.isNotEmpty;
}

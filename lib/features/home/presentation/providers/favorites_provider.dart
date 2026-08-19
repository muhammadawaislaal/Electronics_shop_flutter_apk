import 'package:flutter/material.dart';

/// FavoritesProvider - Manages favorite products state
/// Handles adding and removing products from favorites
///
/// Usage:
/// ```dart
/// // Get provider instance
/// final favProvider = Provider.of<FavoritesProvider>(context);
///
/// // Toggle favorite
/// favProvider.toggleFavorite(productName);
///
/// // Check if favorite
/// bool isFav = favProvider.isFavorite(productName);
/// ```
class FavoritesProvider extends ChangeNotifier {
  // Private set to store favorite product names
  // Using Set for O(1) lookup performance
  final Set<String> _favoriteProducts = {};

  /// Getter to access favorite products (read-only)
  Set<String> get favoriteProducts => Set.unmodifiable(_favoriteProducts);

  /// Get count of favorite products
  int get favoriteCount => _favoriteProducts.length;

  /// Check if a product is in favorites
  ///
  /// [productName] - Name of the product to check
  /// Returns true if product is in favorites, false otherwise
  bool isFavorite(String productName) {
    return _favoriteProducts.contains(productName);
  }

  /// Add product to favorites
  ///
  /// [productName] - Name of the product to add
  void addFavorite(String productName) {
    _favoriteProducts.add(productName);
    notifyListeners();
  }

  /// Remove product from favorites
  ///
  /// [productName] - Name of the product to remove
  void removeFavorite(String productName) {
    _favoriteProducts.remove(productName);
    notifyListeners();
  }

  /// Toggle favorite status of a product
  /// If product is in favorites, remove it
  /// If product is not in favorites, add it
  ///
  /// [productName] - Name of the product to toggle
  void toggleFavorite(String productName) {
    if (_favoriteProducts.contains(productName)) {
      _favoriteProducts.remove(productName);
    } else {
      _favoriteProducts.add(productName);
    }
    notifyListeners();
  }

  /// Clear all favorites
  void clearFavorites() {
    _favoriteProducts.clear();
    notifyListeners();
  }

  /// Check if favorites is empty
  bool get isEmpty => _favoriteProducts.isEmpty;

  /// Check if favorites has items
  bool get isNotEmpty => _favoriteProducts.isNotEmpty;
}

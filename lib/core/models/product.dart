class Product {
  final String id;
  final String name;
  final String? nameUrdu;
  final String? description;
  final double price;
  final String? imageUrl;
  final String? category;
  final int stockQuantity;
  final bool isActive;

  const Product({
    required this.id,
    required this.name,
    this.nameUrdu,
    this.description,
    required this.price,
    this.imageUrl,
    this.category,
    required this.stockQuantity,
    required this.isActive,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      nameUrdu: map['name_urdu'] as String?,
      description: map['description'] as String?,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String?,
      category: map['category'] as String?,
      stockQuantity: map['stock_quantity'] as int? ?? 0,
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'name': name,
      'name_urdu': nameUrdu,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'category': category,
      'stock_quantity': stockQuantity,
      'is_active': isActive,
    };
  }

  static const Map<String, String> _categoryEmojis = {
    'fruits': '🍎',
    'vegetables': '🥬',
    'dairy': '🥛',
    'meat': '🥩',
    'bakery': '🍞',
    'snacks': '🍿',
    'beverages': '🥤',
  };

  String get emoji => emojiForCategory(category);

  static String emojiForCategory(String? category) =>
      _categoryEmojis[category?.toLowerCase()] ?? '🛒';

  /// Shapes this product to match the `Map<String, dynamic>` structure the
  /// (pre-existing, UI-kit) product cards/details screen already render,
  /// so no widget code needs to change to consume real data.
  Map<String, dynamic> toLegacyDisplayMap() {
    return {
      'id': id,
      'name': name,
      'nameUrdu': nameUrdu ?? '',
      'description': description ?? '',
      'price': 'Rs. ${price.toStringAsFixed(2)}',
      'priceValue': price,
      'imageUrl': imageUrl,
      'emoji': emoji,
      'rating': 4.5,
      'category': category ?? '',
      'inStock': stockQuantity > 0,
    };
  }
}

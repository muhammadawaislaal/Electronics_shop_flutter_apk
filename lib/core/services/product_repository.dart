import 'dart:math';
import 'dart:typed_data';

import 'package:groccery/core/models/product.dart';
import 'package:groccery/core/services/supabase_client.dart';

class ProductRepository {
  /// Owner-only: uploads image bytes to the `product-images` bucket and
  /// returns its public URL. [fileExtension] should not include the dot
  /// (e.g. "jpg").
  Future<String> uploadProductImage(
    Uint8List bytes,
    String fileExtension,
  ) async {
    final uniqueId =
        '${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(1 << 32)}';
    final path = '$uniqueId.$fileExtension';
    await supabase.storage.from('product-images').uploadBinary(path, bytes);
    return supabase.storage.from('product-images').getPublicUrl(path);
  }

  /// Products visible to customers (active only).
  Future<List<Product>> fetchActiveProducts() async {
    final rows = await supabase
        .from('products')
        .select()
        .eq('is_active', true)
        .order('created_at');
    return (rows as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Server-side search, active products only. Matches if ANY word of the
  /// query appears in the name, description, or category — not just an
  /// exact substring match of the whole phrase — so e.g. "fresh apple"
  /// still finds a product simply named "Apple".
  Future<List<Product>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !w.contains(','))
        .toSet();
    if (words.isEmpty) return [];

    final orFilter = words
        .map(
          (w) =>
              'name.ilike.%$w%,description.ilike.%$w%,category.ilike.%$w%',
        )
        .join(',');

    final rows = await supabase
        .from('products')
        .select()
        .eq('is_active', true)
        .or(orFilter)
        .order('name');
    return (rows as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Active products in a given category (case-insensitive match).
  Future<List<Product>> fetchByCategory(String category) async {
    final rows = await supabase
        .from('products')
        .select()
        .eq('is_active', true)
        .ilike('category', category)
        .order('name');
    return (rows as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Distinct category names among active products, for the Categories
  /// screen — derived from real data instead of a hardcoded list.
  /// Grouped case-insensitively (e.g. "fruit" and "Fruits" count as the same
  /// category) so free-typed casing variants don't fragment into separate
  /// tiles; the first-seen casing for each group is kept for display.
  Future<List<String>> fetchDistinctCategories() async {
    final rows = await supabase
        .from('products')
        .select('category')
        .eq('is_active', true)
        .not('category', 'is', null);
    final categories = <String, String>{};
    for (final row in rows as List) {
      final category = (row as Map<String, dynamic>)['category'] as String?;
      final trimmed = category?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        categories.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
      }
    }
    final sorted = categories.values.toList()..sort();
    return sorted;
  }

  /// All products regardless of active state — owner-only view.
  Future<List<Product>> fetchAllProducts() async {
    final rows = await supabase
        .from('products')
        .select()
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => Product.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Owner-only: create a new product.
  Future<void> createProduct(Product product) async {
    await supabase.from('products').insert(product.toInsertMap());
  }

  /// Owner-only: update an existing product's fields.
  Future<void> updateProduct(String id, Product product) async {
    await supabase.from('products').update(product.toInsertMap()).eq('id', id);
  }

  /// Owner-only: toggle a product's active/inactive state.
  Future<void> setActive(String id, bool isActive) async {
    await supabase
        .from('products')
        .update({'is_active': isActive})
        .eq('id', id);
  }

  /// Owner-only: permanently delete a product.
  Future<void> deleteProduct(String id) async {
    await supabase.from('products').delete().eq('id', id);
  }
}

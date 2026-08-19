import 'package:flutter/material.dart';

import 'package:groccery/core/models/product.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/features/home/presentation/screens/category_items_screen.dart';

/// Categories Screen - Momin Store
/// Categories are derived from the distinct categories of real, active
/// products in Supabase, rather than a fixed hardcoded list.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ProductRepository _productRepository = ProductRepository();
  late Future<List<String>> _categoriesFuture;

  // Pastel color palette for vibrant backgrounds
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
    _categoriesFuture = _productRepository.fetchDistinctCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Categories', showBackButton: true),
      body: FutureBuilder<List<String>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final categories = snapshot.data ?? [];
          if (categories.isEmpty) {
            return const Center(child: Text('No categories available yet.'));
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
                childAspectRatio: 0.85,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return _buildCategoryCard(context, categories[index], index);
              },
            ),
          );
        },
      ),
    );
  }

  /// Builds a single category card with vibrant pastel background
  Widget _buildCategoryCard(BuildContext context, String category, int index) {
    final backgroundColor = _pastelColors[index % _pastelColors.length];
    final emoji = Product.emojiForCategory(category);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryItemsScreen(
              categoryName: category,
              categoryIcon: emoji,
            ),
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                category,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

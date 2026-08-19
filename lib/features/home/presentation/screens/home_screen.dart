import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/models/product.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/core/widgets/product_name_label.dart';
import 'package:groccery/features/auth/presentation/providers/auth_provider.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/providers/favorites_provider.dart';
import 'package:groccery/features/home/presentation/screens/search_screen.dart';
import 'package:groccery/features/home/presentation/screens/categories_screen.dart';
import 'package:groccery/features/home/presentation/screens/favorites_screen.dart';
import 'package:groccery/features/home/presentation/screens/cart_screen.dart';
import 'package:groccery/features/home/presentation/screens/profile_screen.dart';
import 'package:groccery/features/home/presentation/screens/all_items_screen.dart';
import 'package:groccery/features/home/presentation/screens/product_details_screen.dart';
import 'package:groccery/features/home/presentation/screens/category_items_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Custom clipper for creating curved header background
class CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);

    // Create a smooth quadratic bezier curve
    path.quadraticBezierTo(
      size.width / 2, // Control point X (center)
      size.height + 20, // Control point Y (curve outward/downward)
      size.width, // End point X
      size.height - 40, // End point Y
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Custom curved header widget for modern, high-end look
class HomeHeader extends StatelessWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationTap;
  final VoidCallback onSearchTap;

  const HomeHeader({
    super.key,
    required this.onProfileTap,
    required this.onNotificationTap,
    required this.onSearchTap,
  });

  /// Returns "Good Morning"/"Good Afternoon"/"Good Evening" based on the
  /// device's current local time.
  static String _timeOfDayGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final headerHeight = screenHeight * 0.25; // 25% of screen height
    final fullName = context.watch<AuthProvider>().profile?.fullName;
    final firstName = (fullName == null || fullName.trim().isEmpty)
        ? null
        : fullName.trim().split(RegExp(r'\s+')).first;

    return SizedBox(
      height: headerHeight + 30, // Extra space for floating search bar
      child: Stack(
        children: [
          // Curved Background
          ClipPath(
            clipper: CurvedHeaderClipper(),
            child: Container(
              height: headerHeight,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Location and Icons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Location Section
                          Row(
                            children: [
                              const Icon(
                                Iconsax.location,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Kohat, Pakistan',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),

                          // Profile and Notification Icons
                          Row(
                            children: [
                              // Notification Icon
                              GestureDetector(
                                onTap: onNotificationTap,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Stack(
                                    children: [
                                      const Icon(
                                        Iconsax.notification,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFE67E22),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              // Profile Avatar
                              GestureDetector(
                                onTap: onProfileTap,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                  child: const Icon(
                                    Iconsax.profile_circle,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Greeting Text
                      Text(
                        firstName == null
                            ? '${_timeOfDayGreeting()}!'
                            : '${_timeOfDayGreeting()}, $firstName',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Floating Search Bar
          Positioned(
            bottom: 0,
            left: 20,
            right: 20,
            child: GestureDetector(
              onTap: onSearchTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Iconsax.search_normal,
                      color: Color(0xFF95A5A6),
                      size: 24,
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Text(
                        'Search for vegetables...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF95A5A6),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Iconsax.filter,
                        color: Color(0xFF2ECC71),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Home Content Widget - Contains all the home screen specific content
/// Extracted from HomeScreen to enable persistent bottom navigation
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  int _currentBannerIndex = 0;
  late PageController _bannerController;
  final ProductRepository _productRepository = ProductRepository();
  List<Map<String, dynamic>> _products = [];
  bool _isLoadingProducts = true;

  // Pastel colors cycled across whatever real categories exist.
  static const List<Color> _categoryColors = [
    Color(0xFFE8F5E9),
    Color(0xFFF1F8E9),
    Color(0xFFFFF3E0),
    Color(0xFFFFEBEE),
    Color(0xFFFFF8E1),
    Color(0xFFE3F2FD),
    Color(0xFFF3E5F5),
    Color(0xFFE0F2F1),
  ];

  /// Derived from the already-loaded [_products] — real categories/counts,
  /// no separate query needed. Grouped case-insensitively so free-typed
  /// casing variants (e.g. "fruit" vs "Fruits") don't fragment into
  /// separate tiles; the first-seen casing is kept for display.
  List<Map<String, dynamic>> get _categories {
    final counts = <String, int>{};
    final displayNames = <String, String>{};
    for (final product in _products) {
      final category = product['category'] as String?;
      if (category == null || category.isEmpty) continue;
      final key = category.toLowerCase();
      displayNames.putIfAbsent(key, () => category);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final keys = counts.keys.toList()..sort();
    return [
      for (var i = 0; i < keys.length; i++)
        {
          'name': displayNames[keys[i]]!,
          'icon': Product.emojiForCategory(keys[i]),
          'color': _categoryColors[i % _categoryColors.length],
          'count': '${counts[keys[i]]} item${counts[keys[i]] == 1 ? '' : 's'}',
        },
    ];
  }

  // Promotional Banners Data - Realistic High-End Design
  // NOTE: Add these high-quality images to your assets/images/ folder:
  // - banner_fresh_produce.jpg (fresh fruits/vegetables background)
  // Banner data with gradient colors (no external images needed)
  static const List<Map<String, dynamic>> _banners = [
    {
      'title': '50% OFF',
      'subtitle': 'On First Order',
      'description': 'Get amazing discounts on your first grocery order',
      'emoji': '🛒',
      'gradientColors': [Color(0xFF2ECC71), Color(0xFF27AE60)],
    },
    {
      'title': 'FREE DELIVERY',
      'subtitle': 'Orders Above Rs. 2000',
      'description': 'No delivery charges for orders over Rs. 2000',
      'emoji': '🚚',
      'gradientColors': [Color(0xFF3498DB), Color(0xFF2980B9)],
    },
    {
      'title': 'FRESH DAILY',
      'subtitle': 'Farm to Door',
      'description': 'Fresh groceries delivered daily from local farms',
      'emoji': '🥬',
      'gradientColors': [Color(0xFFE67E22), Color(0xFFD35400)],
    },
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
    _startBannerAutoScroll();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await _productRepository.fetchActiveProducts();
      if (!mounted) return;
      setState(() {
        _products = products.map((p) => p.toLegacyDisplayMap()).toList();
        _isLoadingProducts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingProducts = false);
    }
  }

  /// Adds a product card's map (from [Product.toLegacyDisplayMap]) to the
  /// cart. Guards against demo items with no real product id.
  void _addToCart(Map<String, dynamic> product) {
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
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _startBannerAutoScroll() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _bannerController.hasClients) {
        int nextPage = (_currentBannerIndex + 1) % _banners.length;
        _bannerController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _startBannerAutoScroll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 70), // Prevent content overlap
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Curved Header
            HomeHeader(
              onProfileTap: () {
                // Handle profile tap - no navigation needed since it's handled by IndexedStack
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Use bottom navigation to access Profile'),
                    backgroundColor: Color(0xFF2ECC71),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              onNotificationTap: () {
                // Handle notification tap
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifications clicked'),
                    backgroundColor: Color(0xFF2ECC71),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              onSearchTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SearchScreen()),
                );
              },
            ),

            const SizedBox(height: 25),

            // Promotional Banner Slider
            _buildPromotionalBanners(),

            const SizedBox(height: 30),

            // Categories Section
            _buildCategoriesSection(),

            const SizedBox(height: 30),

            // Popular Drinks Section
            _buildPopularDrinksSection(),

            const SizedBox(height: 30), // Reduced space since we have padding
          ],
        ),
      ),
    );
  }

  /// Builds promotional banner slider
  Widget _buildPromotionalBanners() {
    return Column(
      children: [
        Container(
          height: 170,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              final gradientColors = banner['gradientColors'] as List<Color>;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors[0].withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      // Left Side - Text Content
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Title
                            Text(
                              banner['title'],
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            // Subtitle
                            Text(
                              banner['subtitle'],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.95),
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Description
                            Text(
                              banner['description'],
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontFamily: 'Poppins',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            // Shop Now Button
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Shop Now',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: gradientColors[0],
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Right Side - Emoji
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            banner['emoji'],
                            style: const TextStyle(fontSize: 35),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 15),

        // Banner Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: index == _currentBannerIndex ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: index == _currentBannerIndex
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFFBDC3C7),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  /// Builds categories section with expanded data
  Widget _buildCategoriesSection() {
    return Column(
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoriesScreen(),
                    ),
                  );
                },
                child: const Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE67E22),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Categories Grid
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return Container(
                width: 90,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CategoryItemsScreen(
                          categoryName: category['name'],
                          categoryIcon: category['icon'],
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: category['color'],
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF2ECC71,
                          ).withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          category['icon'],
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['name'],
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2C3E50),
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          category['count'],
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Builds products section with hybrid grid-list layout
  Widget _buildPopularDrinksSection() {
    // Split the products data
    final topProducts = _products.take(2).toList(); // First 2 items
    final bottomProducts = _products.skip(2).toList(); // Remaining items

    return Column(
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Our Products',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const AllItemsScreen(title: 'All Products'),
                    ),
                  );
                },
                child: const Text(
                  'See All',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE67E22),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (_isLoadingProducts)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_products.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Center(
              child: Text(
                'No products available yet. Check back soon!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          )
        else ...[
          // Top Section: Featured Grid (First 2 items)
          _buildFeaturedGrid(topProducts),

          const SizedBox(height: 20),

          // Bottom Section: Vertical List (Remaining items)
          _buildVerticalProductList(bottomProducts),
        ],
      ],
    );
  }

  /// Builds the featured grid for top 2 products
  Widget _buildFeaturedGrid(List<Map<String, dynamic>> products) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          // Tall enough to fit a 2-line name (English + Urdu, when shown)
          // plus description and price row without overflowing.
          childAspectRatio: 0.56,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          return _buildFeaturedProductCard(products[index]);
        },
      ),
    );
  }

  /// Builds the vertical list for remaining products
  Widget _buildVerticalProductList(List<Map<String, dynamic>> products) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: products.map((product) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: _buildHorizontalProductCard(product),
          );
        }).toList(),
      ),
    );
  }

  /// Builds featured product card for grid (slightly prominent)
  Widget _buildFeaturedProductCard(Map<String, dynamic> product) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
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
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Stack(
                  children: [
                    // Product Image
                    Positioned.fill(
                      child: Hero(
                        tag: 'featured_product_${product['name']}',
                        child: ProductImage(
                          imageUrl: product['imageUrl'] as String?,
                          emoji: product['emoji'],
                          emojiFontSize: 50,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                      ),
                    ),

                    // Featured Badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE67E22), // Orange for featured
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Featured',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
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
                              padding: const EdgeInsets.all(4),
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
                              child: Icon(
                                isFavorite ? Iconsax.heart : Iconsax.heart_copy,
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
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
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

                    const SizedBox(height: 2),

                    // Product Description
                    Text(
                      product['description'],
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                        fontFamily: 'Poppins',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    // Price and Add Button Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Price
                        Text(
                          product['price'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2ECC71),
                            fontFamily: 'Poppins',
                          ),
                        ),

                        // Add Button
                        GestureDetector(
                          onTap: () => _addToCart(product),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2ECC71),
                              borderRadius: BorderRadius.circular(10),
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
    );
  }

  /// Builds horizontal product card for list view
  Widget _buildHorizontalProductCard(Map<String, dynamic> product) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        // IntrinsicHeight makes the row grow to fit a 2-line name (English
        // + Urdu, when shown) instead of clipping at a fixed height.
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Product Image
              Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Hero(
                    tag: 'horizontal_product_${product['name']}',
                    child: ProductImage(
                      imageUrl: product['imageUrl'] as String?,
                      emoji: product['emoji'],
                      emojiFontSize: 35,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Product Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8, // Reduced from 12 to 8 for better spacing
                    horizontal: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Name and Rating
                      Row(
                        children: [
                          Expanded(
                            child: ProductNameLabel(
                              name: product['name'],
                              nameUrdu: product['nameUrdu'] as String?,
                              nameStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                                fontFamily: 'Poppins',
                              ),
                              urduStyle: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF2C3E50),
                                fontFamily: 'Poppins',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2ECC71),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Iconsax.star_copy,
                                  color: Colors.white,
                                  size: 10,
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
                        ],
                      ),

                      // Description
                      Text(
                        product['description'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontFamily: 'Poppins',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Price and Add Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize
                                .min, // Prevents unnecessary expansion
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
                            onTap: () => _addToCart(product),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2ECC71),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF2ECC71,
                                    ).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Iconsax.add,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Favorite Button
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Consumer<FavoritesProvider>(
                  builder: (context, favorites, _) {
                    final isFavorite = favorites.isFavorite(
                      product['name'] as String,
                    );
                    return GestureDetector(
                      onTap: () =>
                          favorites.toggleFavorite(product['name'] as String),
                      child: Container(
                        padding: const EdgeInsets.all(6),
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
                        child: Icon(
                          isFavorite ? Iconsax.heart : Iconsax.heart_copy,
                          color: const Color(0xFF2ECC71),
                          size: 18,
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
    );
  }
}

/// Main Home Screen with Persistent Bottom Navigation
/// Uses IndexedStack to maintain state across tabs
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedBottomNavIndex = 0;

  // List of screens for IndexedStack
  final List<Widget> _pages = [
    const HomeContent(),
    const FavoritesScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      extendBody: true, // Allow body to extend behind bottom nav
      body: IndexedStack(index: _selectedBottomNavIndex, children: _pages),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Builds modern curved navigation bar with proper visibility
  Widget _buildBottomNavigationBar() {
    return CurvedNavigationBar(
      index: _selectedBottomNavIndex,
      backgroundColor:
          Colors.transparent, // Transparent background for floating effect
      color: const Color(0xFF2ECC71), // Button background color (green)
      animationDuration: const Duration(milliseconds: 300), // 300ms animation
      height: 60.0, // Sleek height of 60
      items: [
        // Home icon
        const Icon(Iconsax.home, size: 26, color: Colors.white),
        // Favorites icon
        const Icon(Iconsax.heart_copy, size: 26, color: Colors.white),
        // Cart icon with item-count badge
        Consumer<CartProvider>(
          builder: (context, cart, _) {
            final count = cart.totalQuantity;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Iconsax.shopping_cart,
                  size: 26,
                  color: Colors.white,
                ),
                if (count > 0)
                  Positioned(
                    top: -6,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(minWidth: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE67E22),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        // Profile icon
        const Icon(Iconsax.profile_circle, size: 26, color: Colors.white),
      ],
      onTap: (index) {
        setState(() {
          _selectedBottomNavIndex = index;
        });
      },
    );
  }
}

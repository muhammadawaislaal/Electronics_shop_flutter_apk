import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/screens/search_results_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Premium Search Screen - Momin Store
/// Features: Popular tags with chips, horizontal list results with Add button
/// Design: Poppins font, #2ECC71 primary, #F8F9FA background
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final ProductRepository _productRepository = ProductRepository();
  List<Map<String, dynamic>> _allProducts = [];

  final List<String> _popularTags = [
    'Milk',
    'Bread',
    'Eggs',
    'Vegetables',
    'Fruits',
    'Snacks',
    'Beverages',
    'Dairy',
  ];

  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _searchResults = [];
    _loadProducts();
    _initSpeech();
  }

  /// Requests the mic/speech permissions and prepares the on-device recognizer.
  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _isListening = false);
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice search error: ${error.errorMsg}')),
        );
      },
    );
    if (mounted) setState(() => _speechAvailable = available);
  }

  /// Starts or stops listening for a spoken product query.
  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voice search is not available on this device'),
        ),
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        _searchController.text = result.recognizedWords;
        _searchController.selection = TextSelection.fromPosition(
          TextPosition(offset: _searchController.text.length),
        );
        _performSearch(result.recognizedWords);
        if (result.finalResult) {
          setState(() => _isListening = false);
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.search,
        partialResults: true,
        cancelOnError: true,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final products = await _productRepository.fetchActiveProducts();
    if (!mounted) return;
    setState(() {
      _allProducts = products
          .map(
            (p) => {
              'id': p.id,
              'name': p.name,
              'nameUrdu': p.nameUrdu,
              'description': p.description ?? '',
              'price': p.price,
              'emoji': p.emoji,
              'imageUrl': p.imageUrl,
            },
          )
          .toList();
    });
  }

  void _performSearch(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _searchResults = [];
      } else {
        // Match if ANY word of the query appears in the product name, not
        // just an exact substring match of the whole phrase — so "fresh
        // apple" still finds a product simply named "Apple".
        final words = query
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty);
        _searchResults = _allProducts.where((product) {
          final name = (product['name'] as String).toLowerCase();
          return words.any((w) => name.contains(w));
        }).toList();
      }
    });
  }

  void _searchByTag(String tag) {
    _searchController.text = tag;
    _performSearch(tag);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),

          if (_isListening)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.microphone, color: Color(0xFF2ECC71)),
                  const SizedBox(width: 8),
                  Text(
                    'Listening... speak a product name',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),

          // Show popular tags when not searching, otherwise show results
          Expanded(
            child: !_isSearching
                ? _buildPopularTags()
                : (_searchResults.isEmpty
                      ? _buildEmptyState()
                      : _buildSearchResults()),
          ),
        ],
      ),
    );
  }

  /// Builds the app bar with search field
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.backgroundWhite,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        ),
        child: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _performSearch,
          onSubmitted: (query) {
            if (query.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchResultsScreen(searchQuery: query),
                ),
              );
            }
          },
          style: const TextStyle(fontSize: 15, fontFamily: 'Poppins'),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Search products...',
            hintStyle: const TextStyle(
              color: AppColors.textLight,
              fontFamily: 'Poppins',
            ),
            prefixIcon: const Icon(
              Iconsax.search_normal,
              color: Color(0xFF2ECC71),
              size: 22,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _isListening ? Iconsax.microphone_slash : Iconsax.microphone,
                color: _isListening
                    ? const Color(0xFF2ECC71)
                    : AppColors.textLight,
                size: 22,
              ),
              tooltip: 'Search by voice',
              onPressed: _toggleListening,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
          ),
        ),
      ),
      actions: [
        if (_searchController.text.isNotEmpty)
          IconButton(
            icon: const Icon(
              Iconsax.close_circle,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _searchController.clear();
                _searchResults = [];
                _isSearching = false;
              });
            },
          ),
      ],
    );
  }

  /// Builds popular tags section
  Widget _buildPopularTags() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Popular Tags',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _popularTags.map((tag) {
              return _buildTagChip(tag);
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xxl),
          // Optional: Show trending products
          const Text(
            'Trending Products',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ..._allProducts.take(4).map((product) => _buildProductTile(product)),
        ],
      ),
    );
  }

  /// Builds a tag chip
  Widget _buildTagChip(String tag) {
    return GestureDetector(
      onTap: () => _searchByTag(tag),
      child: Chip(
        label: Text(
          tag,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF2ECC71),
            fontFamily: 'Poppins',
          ),
        ),
        backgroundColor: const Color(0xFF2ECC71).withValues(alpha: 0.1),
        side: const BorderSide(color: Color(0xFF2ECC71), width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// Builds the search results list
  Widget _buildSearchResults() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final product = _searchResults[index];
        return _buildProductTile(product);
      },
    );
  }

  /// Builds a single product tile (horizontal list tile)
  Widget _buildProductTile(Map<String, dynamic> product) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ProductImage(
              imageUrl: product['imageUrl'] as String?,
              emoji: product['emoji'],
              emojiFontSize: 32,
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          const SizedBox(width: 12),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs. ${product['price'].toStringAsFixed(2)}',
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

          // Add button
          GestureDetector(
            onTap: () {
              context.read<CartProvider>().addItem({
                'id': product['id'],
                'name': product['name'],
                'nameUrdu': product['nameUrdu'],
                'description': product['description'],
                'price': product['price'],
                'emoji': product['emoji'],
                'imageUrl': product['imageUrl'],
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product['name']} added to cart'),
                  duration: const Duration(seconds: 1),
                  backgroundColor: const Color(0xFF2ECC71),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Add',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds empty state when no results found
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.search_normal, size: 80, color: AppColors.textLight),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'No products found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Try searching with different keywords',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textLight,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

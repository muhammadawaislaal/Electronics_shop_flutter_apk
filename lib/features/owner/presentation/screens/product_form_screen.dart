import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:groccery/core/models/product.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/custom_button.dart';
import 'package:groccery/core/widgets/product_image.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Owner: Add or Edit a product. If [product] is null this creates a new
/// product; otherwise it edits the given one.
class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productRepository = ProductRepository();
  final _imagePicker = ImagePicker();

  late final _nameController = TextEditingController(
    text: widget.product?.name ?? '',
  );
  late final _nameUrduController = TextEditingController(
    text: widget.product?.nameUrdu ?? '',
  );
  late final _descriptionController = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final _priceController = TextEditingController(
    text: widget.product?.price.toString() ?? '',
  );

  // The store's designed categories (each has a matching emoji in
  // Product.emojiForCategory) — a dropdown keeps every product on one of
  // these exact values instead of free-typed variants that silently fall
  // back to the generic cart emoji and don't group with the rest.
  static const List<String> _designedCategories = ['Fruits', 'Vegetables'];
  String? _selectedCategory;
  late final _stockController = TextEditingController(
    text: widget.product?.stockQuantity.toString() ?? '0',
  );
  late bool _isActive = widget.product?.isActive ?? true;
  bool _isSubmitting = false;

  // Existing (already-uploaded) image URL, kept if the owner doesn't pick
  // a new photo. Replaced once a new photo is picked+uploaded.
  String? _existingImageUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageExtension;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    _existingImageUrl = widget.product?.imageUrl;
    final existing = widget.product?.category?.trim();
    if (existing != null && existing.isNotEmpty) {
      _selectedCategory = _designedCategories.firstWhere(
        (c) => c.toLowerCase() == existing.toLowerCase(),
        orElse: () => existing,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrduController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final extension = picked.name.contains('.')
        ? picked.name.split('.').last.toLowerCase()
        : 'jpg';

    if (!mounted) return;
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageExtension = extension;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      // Upload the newly picked photo (if any) before writing the row.
      String? imageUrl = _existingImageUrl;
      if (_pickedImageBytes != null) {
        imageUrl = await _productRepository.uploadProductImage(
          _pickedImageBytes!,
          _pickedImageExtension ?? 'jpg',
        );
      }

      final product = Product(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        nameUrdu: _nameUrduController.text.trim().isEmpty
            ? null
            : _nameUrduController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        imageUrl: imageUrl,
        category: _selectedCategory,
        stockQuantity: int.parse(_stockController.text.trim()),
        isActive: _isActive,
      );

      if (_isEditing) {
        await _productRepository.updateProduct(widget.product!.id, product);
      } else {
        await _productRepository.createProduct(product);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save product: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Product' : 'Add Product',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImagePicker(),
                const SizedBox(height: AppSpacing.lg),
                _buildField(
                  controller: _nameController,
                  label: 'Product Name',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildField(
                  controller: _nameUrduController,
                  label: 'Product Name (Urdu, optional)',
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildField(
                  controller: _descriptionController,
                  label: 'Description (optional)',
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _priceController,
                        label: 'Price',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          final parsed = double.tryParse((v ?? '').trim());
                          if (parsed == null || parsed < 0) {
                            return 'Invalid price';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildField(
                        controller: _stockController,
                        label: 'Stock Qty',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final parsed = int.tryParse((v ?? '').trim());
                          if (parsed == null || parsed < 0) {
                            return 'Invalid qty';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildCategoryDropdown(),
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Active (visible to customers)',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
                const SizedBox(height: AppSpacing.xxl),
                CustomButton(
                  text: _isSubmitting
                      ? 'Saving...'
                      : (_isEditing ? 'Save Changes' : 'Add Product'),
                  onPressed: _isSubmitting ? () {} : _save,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _hasImage => _pickedImageBytes != null || _existingImageUrl != null;

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
          border: Border.all(
            color: _hasImage ? AppColors.border : AppColors.primary,
            width: _hasImage ? 1 : 2,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_hasImage)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
                child: _pickedImageBytes != null
                    ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                    : ProductImage(imageUrl: _existingImageUrl, emoji: '🛒'),
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.camera, size: 36, color: AppColors.primary),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to add product photo',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            if (_hasImage)
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.camera,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    // If an existing product's category isn't one of the designed options
    // (legacy free-typed data), keep it selectable so saving doesn't
    // silently wipe it out.
    final options = List<String>.from(_designedCategories);
    if (_selectedCategory != null && !options.contains(_selectedCategory)) {
      options.insert(0, _selectedCategory!);
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: 'Category (optional)',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      hint: const Text(
        'Select a category',
        style: TextStyle(fontFamily: 'Poppins'),
      ),
      items: [
        for (final category in options)
          DropdownMenuItem(value: category, child: Text(category)),
      ],
      onChanged: (value) => setState(() => _selectedCategory = value),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextDirection? textDirection,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textDirection: textDirection,
      style: const TextStyle(fontFamily: 'Poppins'),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      validator: validator,
    );
  }
}

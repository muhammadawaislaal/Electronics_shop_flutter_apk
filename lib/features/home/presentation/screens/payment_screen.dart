import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/custom_button.dart';
import 'package:groccery/features/home/presentation/screens/order_confirmation_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Payment Screen - Select payment method and enter card details
/// Shows payment options (PayPal, Credit Card, Apple Pay) and card form
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _monthYearController = TextEditingController();
  final _cvvController = TextEditingController();

  String _selectedPaymentMethod = 'Credit Card';

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _monthYearController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _handleMakePayment() {
    if (_selectedPaymentMethod == 'Credit Card') {
      if (_formKey.currentState!.validate()) {
        // Navigate to order confirmation screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const OrderConfirmationScreen(),
          ),
        );
      }
    } else {
      // Handle other payment methods - navigate directly for demo
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const OrderConfirmationScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(),

            // Payment content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  children: [
                    // Payment method options
                    _buildPaymentMethods(),

                    const SizedBox(height: AppSpacing.xxl),

                    // Card form (only show if Credit Card is selected)
                    if (_selectedPaymentMethod == 'Credit Card')
                      _buildCardForm(),
                  ],
                ),
              ),
            ),

            // Make Payment button
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  /// Builds the app bar with iOS style back button
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return const CustomAppBar(title: 'Payment', showBackButton: true);
  }

  /// Builds the progress indicator
  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.lg,
      ),
      color: AppColors.backgroundWhite,
      child: Row(
        children: [
          // Step 1 - Completed
          _buildProgressStep(stepNumber: 1, isCompleted: true, isActive: false),

          // Line between steps
          Expanded(child: Container(height: 2, color: const Color(0xFFE0E0E0))),

          // Step 2 - Active
          _buildProgressStep(stepNumber: 2, isCompleted: false, isActive: true),
        ],
      ),
    );
  }

  /// Builds a single progress step
  Widget _buildProgressStep({
    required int stepNumber,
    required bool isCompleted,
    required bool isActive,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isCompleted || isActive
            ? AppColors.buttonPrimary
            : const Color(0xFFE0E0E0),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Iconsax.tick_circle, color: Colors.white, size: 20)
            : Text(
                '$stepNumber',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
      ),
    );
  }

  /// Builds payment method options
  Widget _buildPaymentMethods() {
    return Row(
      children: [
        Expanded(
          child: _buildPaymentMethodCard(
            icon: Iconsax.paypal,
            label: 'Papal',
            method: 'PayPal',
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: _buildPaymentMethodCard(
            icon: Iconsax.card,
            label: 'Credit Card',
            method: 'Credit Card',
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: _buildPaymentMethodCard(
            icon: Iconsax.apple,
            label: 'Apple Pay',
            method: 'Apple Pay',
          ),
        ),
      ],
    );
  }

  /// Builds a single payment method card
  Widget _buildPaymentMethodCard({
    required IconData icon,
    required String label,
    required String method,
  }) {
    final isSelected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.buttonPrimary : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xFF808080)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the card form
  Widget _buildCardForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Name on the card
          _buildTextField(
            controller: _cardNameController,
            hintText: 'Name On The Card',
          ),

          const SizedBox(height: AppSpacing.lg),

          // Card number
          _buildTextField(
            controller: _cardNumberController,
            hintText: 'Card Number',
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: AppSpacing.lg),

          // Month/Year and CVV
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _monthYearController,
                  hintText: 'Month/Year',
                  keyboardType: TextInputType.datetime,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: _buildTextField(
                  controller: _cvvController,
                  hintText: 'CVV',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final hasText = value.text.isNotEmpty;
        return Container(
          decoration: BoxDecoration(
            color: hasText ? Colors.white : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
            boxShadow: hasText
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: 16,
              color: hasText ? AppColors.textPrimary : AppColors.textLight,
              fontWeight: hasText ? FontWeight.w500 : FontWeight.normal,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 16,
                color: AppColors.textLight,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter $hintText';
              }
              return null;
            },
          ),
        );
      },
    );
  }

  /// Builds the bottom button with green color
  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      color: AppColors.backgroundWhite,
      child: CustomButton(
        text: 'Make a Payment',
        onPressed: _handleMakePayment,
      ),
    );
  }
}

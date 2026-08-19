import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/models/address.dart';
import 'package:groccery/core/services/address_repository.dart';
import 'package:groccery/core/services/order_repository.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/features/auth/presentation/providers/auth_provider.dart';
import 'package:groccery/features/home/presentation/providers/cart_provider.dart';
import 'package:groccery/features/home/presentation/screens/order_success_screen.dart';
import 'package:groccery/features/home/presentation/screens/payment_instructions_screen.dart';
import 'package:groccery/features/home/presentation/screens/my_addresses_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Premium Checkout Screen — Cash on Delivery, JazzCash, or EasyPaisa.
class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double subtotal;
  final double deliveryFee;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const int _orderWindowStartHour = 10; // 10 AM PKT
  static const int _orderWindowEndHour = 12; // 12 PM PKT
  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _selectedPaymentMethod = 'cod';
  bool _isProcessingOrder = false;
  final _addressRepository = AddressRepository();
  Future<Address?>? _defaultAddressFuture;

  /// Current time in Pakistan Standard Time (UTC+5, no DST) derived from
  /// the device's UTC clock rather than its local timezone setting, so the
  /// check is correct regardless of what timezone the device is set to.
  DateTime get _nowInPakistan =>
      DateTime.now().toUtc().add(const Duration(hours: 5));

  bool get _isWithinOrderWindow {
    final hour = _nowInPakistan.hour;
    return hour >= _orderWindowStartHour && hour < _orderWindowEndHour;
  }

  String _formatDispatchDate(DateTime pktNow) {
    final tomorrow = pktNow.add(const Duration(days: 1));
    final weekday = _weekdayNames[tomorrow.weekday - 1];
    final month = _monthNames[tomorrow.month - 1];
    return '$weekday, $month ${tomorrow.day}';
  }

  @override
  void initState() {
    super.initState();
    _defaultAddressFuture = _addressRepository.fetchDefaultAddress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Checkout', showBackButton: true),
      body: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Delivery Address Section
                  _buildDeliveryAddressSection(),

                  const SizedBox(height: AppSpacing.xxl),

                  // Payment Method Section
                  _buildPaymentMethodSection(),

                  const SizedBox(height: AppSpacing.xxl),

                  // Order Summary Section
                  _buildOrderSummarySection(),
                ],
              ),
            ),
          ),

          // Fixed Bottom Container with Place Order Button
          _buildBottomContainer(),
        ],
      ),
    );
  }

  /// Builds delivery address section
  Widget _buildDeliveryAddressSection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Iconsax.location,
                  color: Color(0xFF2ECC71),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Delivery Address',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Mock Map Container
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
              border: Border.all(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.map, color: Color(0xFF2ECC71), size: 40),
                  SizedBox(height: 8),
                  Text(
                    'Interactive Map View',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2ECC71),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Address Details — real data from AddressRepository
          FutureBuilder<Address?>(
            future: _defaultAddressFuture,
            builder: (context, snapshot) {
              final address = snapshot.data;
              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(
                    AppDecorations.radiusMedium,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.watch<AuthProvider>().profile?.fullName ??
                          'Customer',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address?.addressText ??
                          'No delivery address saved yet — add one below.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontFamily: 'Poppins',
                        height: 1.4,
                      ),
                    ),
                    if (address?.phone != null &&
                        address!.phone!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Iconsax.call,
                            color: Color(0xFF2ECC71),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            address.phone!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          // Change Address Button
          OutlinedButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MyAddressesScreen(),
                ),
              );
              setState(() {
                _defaultAddressFuture = _addressRepository
                    .fetchDefaultAddress();
              });
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF2ECC71)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Change Address',
              style: TextStyle(
                color: Color(0xFF2ECC71),
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds payment method section with multiple options and dynamic forms
  Widget _buildPaymentMethodSection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE67E22).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Iconsax.card,
                  color: Color(0xFFE67E22),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Cash on Delivery Option
          _buildPaymentOption(
            id: 'cod',
            title: 'Cash on Delivery',
            subtitle: 'Pay when you receive your order',
            icon: Iconsax.money,
            iconColor: const Color(0xFF27AE60),
          ),

          const SizedBox(height: AppSpacing.md),

          // JazzCash Option
          _buildPaymentOption(
            id: 'jazzcash',
            title: 'JazzCash',
            subtitle: 'Pay manually, we verify your transaction',
            icon: Iconsax.mobile,
            iconColor: const Color(0xFFED1C24),
          ),

          const SizedBox(height: AppSpacing.md),

          // EasyPaisa Option
          _buildPaymentOption(
            id: 'easypaisa',
            title: 'EasyPaisa',
            subtitle: 'Pay manually, we verify your transaction',
            icon: Iconsax.mobile,
            iconColor: const Color(0xFF00A651),
          ),
        ],
      ),
    );
  }

  /// Builds individual payment option
  Widget _buildPaymentOption({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    final isSelected = _selectedPaymentMethod == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = id;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2ECC71).withValues(alpha: 0.1)
              : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
          border: Border.all(
            color: isSelected ? const Color(0xFF2ECC71) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Payment Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),

            const SizedBox(width: AppSpacing.lg),

            // Payment Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),

            // Selection Indicator
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF2ECC71)
                      : Colors.grey[400]!,
                  width: 2,
                ),
                color: isSelected
                    ? const Color(0xFF2ECC71)
                    : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Iconsax.tick_circle, color: Colors.white, size: 12)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds order summary section
  Widget _buildOrderSummarySection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF9B59B6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Iconsax.receipt_1,
                  color: Color(0xFF9B59B6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Order Items
          ...widget.cartItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item['quantity']}x ${item['name']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  Text(
                    'Rs. ${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Pricing Breakdown
          _buildPricingRow('Subtotal', widget.subtotal),
          const SizedBox(height: 8),
          _buildPricingRow('Delivery Fee', widget.deliveryFee),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.grey[300]),
          const SizedBox(height: 16),
          _buildPricingRow('Total', widget.total, isTotal: true),
        ],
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
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? const Color(0xFF2C3E50) : Colors.grey[600],
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          'Rs. ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? const Color(0xFF2ECC71) : const Color(0xFF2C3E50),
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  /// Builds the fixed bottom container with place order button
  Widget _buildBottomContainer() {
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
            // Total Amount Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  'Rs. ${widget.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2ECC71),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            // Place Order Button
            Container(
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
                  onTap: _isProcessingOrder ? null : _placeOrder,
                  borderRadius: BorderRadius.circular(16),
                  child: Center(
                    child: _isProcessingOrder
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Place Order',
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
            ),
          ],
        ),
      ),
    );
  }

  /// Shows a confirmation popup when the order is placed outside the
  /// 10 AM - 12 PM (PKT) order window, warning that dispatch will happen
  /// the next day. Returns true if the user confirms (or if already
  /// within the window, in which case no popup is needed).
  Future<bool> _confirmOrderTiming() async {
    if (_isWithinOrderWindow) return true;

    final dispatchDay = _formatDispatchDate(_nowInPakistan);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        ),
        title: Row(
          children: [
            const Icon(Iconsax.clock, color: Color(0xFFE67E22)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Order Window Closed',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'We only dispatch orders placed between 10:00 AM and 12:00 PM (Pakistan time). '
          'Since it\'s outside that window right now, your order will be dispatched on '
          '$dispatchDay instead of today.\n\nDo you want to continue?',
          style: const TextStyle(fontFamily: 'Poppins', height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Confirm Order',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  /// Handles place order action
  void _placeOrder() async {
    final canProceed = await _confirmOrderTiming();
    if (!canProceed || !mounted) return;

    setState(() {
      _isProcessingOrder = true;
    });

    try {
      final address = await _defaultAddressFuture;
      final orderId = await OrderRepository().createOrder(
        widget.cartItems,
        paymentMethod: _selectedPaymentMethod,
        deliveryAddress: address?.addressText,
        deliveryPhone: address?.phone,
      );
      if (!mounted) return;

      context.read<CartProvider>().clearCart();

      if (_selectedPaymentMethod == 'cod') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderSuccessScreen(
              orderId: '#${orderId.substring(0, 8).toUpperCase()}',
              totalAmount: widget.total,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentInstructionsScreen(
              orderId: orderId,
              paymentMethod: _selectedPaymentMethod,
              amount: widget.total,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Could not place order. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

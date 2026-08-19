import 'package:flutter/material.dart';

import 'package:groccery/core/models/order.dart';
import 'package:groccery/core/models/order_item.dart';
import 'package:groccery/core/models/order_status.dart';
import 'package:groccery/core/services/order_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/core/widgets/custom_app_bar.dart';
import 'package:groccery/core/widgets/order_status_timeline.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Owner: single-order detail with live status and full lifecycle actions
/// (approve/reject payment, confirm, ship, cancel).
class OwnerOrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OwnerOrderDetailScreen({super.key, required this.orderId});

  @override
  State<OwnerOrderDetailScreen> createState() => _OwnerOrderDetailScreenState();
}

class _OwnerOrderDetailScreenState extends State<OwnerOrderDetailScreen> {
  final OrderRepository _orderRepository = OrderRepository();
  List<OrderItem>? _items;
  Map<String, String> _customerDirectory = {};
  bool _isUpdating = false;
  String? _proofSignedUrl;

  @override
  void initState() {
    super.initState();
    _loadItems();
    _loadCustomerDirectory();
  }

  Future<void> _loadItems() async {
    final items = await _orderRepository.fetchOrderItems(widget.orderId);
    if (!mounted) return;
    setState(() => _items = items);
  }

  Future<void> _loadCustomerDirectory() async {
    final directory = await _orderRepository.fetchCustomerDirectory();
    if (!mounted) return;
    setState(() => _customerDirectory = directory);
  }

  Future<void> _loadProofUrl(String path) async {
    final url = await _orderRepository.getPaymentProofUrl(path);
    if (!mounted) return;
    setState(() => _proofSignedUrl = url);
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _isUpdating = true);
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _reject(Order order) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        ),
        title: const Text('Reject payment'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            hintText: 'Reason (shown to the customer)',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, reasonController.text.trim()),
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;
    await _runAction(() => _orderRepository.rejectPayment(order.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const CustomAppBar(title: 'Order Details', showBackButton: true),
      body: StreamBuilder<Order?>(
        stream: _orderRepository.watchOrder(widget.orderId),
        builder: (context, snapshot) {
          final order = snapshot.data;
          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (order.paymentScreenshotUrl != null && _proofSignedUrl == null) {
            _loadProofUrl(order.paymentScreenshotUrl!);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCard(order),
                const SizedBox(height: AppSpacing.xxl),
                _buildTimelineCard(order),
                if (order.paymentTransactionId != null) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  _buildPaymentProofCard(order),
                ],
                const SizedBox(height: AppSpacing.xxl),
                _buildItemsCard(),
                const SizedBox(height: AppSpacing.xxl),
                _buildActions(order),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(Order order) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${order.id.substring(0, 8).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                  fontFamily: 'Poppins',
                ),
              ),
              _buildStatusBadge(order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Customer: ${_customerDirectory[order.customerId] ?? 'Loading...'}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Payment: ${order.paymentMethod == 'cod'
                ? 'Cash on Delivery'
                : order.paymentMethod == 'jazzcash'
                ? 'JazzCash'
                : 'EasyPaisa'}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Placed: ${order.createdAt.year}-${order.createdAt.month.toString().padLeft(2, '0')}-${order.createdAt.day.toString().padLeft(2, '0')}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
          ),
          if (order.deliveryAddress != null &&
              order.deliveryAddress!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Delivery Address',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              order.deliveryAddress!,
              style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
            ),
            if (order.deliveryPhone != null &&
                order.deliveryPhone!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                order.deliveryPhone!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            'Rs. ${order.total.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2ECC71),
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(Order order) {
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
          const Text(
            'Order Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          OrderStatusTimeline(
            status: order.status,
            paymentMethod: order.paymentMethod,
            rejectionReason: order.paymentRejectionReason,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentProofCard(Order order) {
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
          const Text(
            'Payment Proof',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Transaction ID: ${order.paymentTransactionId}',
            style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
          ),
          if (order.paymentSubmittedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Submitted: ${order.paymentSubmittedAt!.year}-${order.paymentSubmittedAt!.month.toString().padLeft(2, '0')}-${order.paymentSubmittedAt!.day.toString().padLeft(2, '0')} '
              '${order.paymentSubmittedAt!.hour.toString().padLeft(2, '0')}:${order.paymentSubmittedAt!.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontFamily: 'Poppins',
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (_proofSignedUrl == null)
            const Center(child: CircularProgressIndicator())
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
              child: Image.network(
                _proofSignedUrl!,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 120,
                  color: Colors.grey[200],
                  child: const Center(child: Text('Could not load screenshot')),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItemsCard() {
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
          const Text(
            'Order Items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_items == null)
            const Center(child: CircularProgressIndicator())
          else
            ..._items!.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}x ${item.productName ?? 'Product'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    Text(
                      'Rs. ${(item.unitPrice * item.quantity).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2ECC71),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActions(Order order) {
    switch (order.status) {
      case OrderStatus.cancelled:
        return _infoBanner(
          'This order has been cancelled.',
          const Color(0xFFE74C3C),
        );
      case OrderStatus.delivered:
        return _infoBanner(
          'Delivered — the customer confirmed receipt.',
          const Color(0xFF27AE60),
        );
      case OrderStatus.shipped:
        return _infoBanner(
          'Shipped — waiting for the customer to confirm delivery.',
          const Color(0xFF2ECC71),
        );
      case OrderStatus.awaitingPayment:
        return _infoBanner(
          'Waiting for the customer to submit payment proof.',
          const Color(0xFFF39C12),
        );
      case OrderStatus.paymentRejected:
        return _infoBanner(
          'Payment rejected — waiting for the customer to resubmit.',
          const Color(0xFFE74C3C),
        );
      case OrderStatus.paymentReview:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isUpdating ? null : () => _reject(order),
                icon: const Icon(Iconsax.close_circle, color: Colors.red),
                label: const Text(
                  'Reject',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () => _runAction(
                        () => _orderRepository.approvePayment(order.id),
                      ),
                icon: const Icon(Iconsax.tick_circle, color: Colors.white),
                label: const Text(
                  'Approve',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      case OrderStatus.confirmed:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () => _runAction(
                        () => _orderRepository.cancelOrder(order.id),
                      ),
                icon: const Icon(Iconsax.close_circle, color: Colors.red),
                label: const Text(
                  'Cancel Order',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () => _runAction(
                        () => _orderRepository.markShipped(order.id),
                      ),
                icon: const Icon(Iconsax.truck_fast, color: Colors.white),
                label: const Text(
                  'Mark Shipped',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      case OrderStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () => _runAction(
                        () => _orderRepository.cancelOrder(order.id),
                      ),
                icon: const Icon(Iconsax.close_circle, color: Colors.red),
                label: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isUpdating
                    ? null
                    : () => _runAction(
                        () => _orderRepository.approvePayment(order.id),
                      ),
                icon: const Icon(Iconsax.tick_circle, color: Colors.white),
                label: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusMedium,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _infoBanner(String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(Iconsax.info_circle, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}

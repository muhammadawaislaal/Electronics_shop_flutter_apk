import 'package:flutter/material.dart';

import 'package:groccery/core/models/order.dart';
import 'package:groccery/core/models/order_status.dart';
import 'package:groccery/core/services/order_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/features/owner/presentation/screens/owner_order_detail_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Owner: Order Management — every incoming order, live, filterable by
/// status, with Confirm/Cancel actions reachable via the detail screen.
class OwnerOrdersScreen extends StatefulWidget {
  /// Pre-applied status filter, e.g. when navigated here from a dashboard
  /// stat card ("Needs Action" → pending + awaitingPayment). Cleared as
  /// soon as the owner picks a chip themselves.
  final List<OrderStatus>? initialStatusFilter;

  const OwnerOrdersScreen({super.key, this.initialStatusFilter});

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  final OrderRepository _orderRepository = OrderRepository();
  Map<String, String> _customerNames = {};
  OrderStatus? _filter;
  late List<OrderStatus>? _multiFilter = widget.initialStatusFilter;

  @override
  void initState() {
    super.initState();
    _loadCustomerDirectory();
  }

  Future<void> _loadCustomerDirectory() async {
    final directory = await _orderRepository.fetchCustomerDirectory();
    if (!mounted) return;
    setState(() => _customerNames = directory);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilterChips(),
        Expanded(
          child: StreamBuilder<List<Order>>(
            stream: _orderRepository.watchAllOrders(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final orders = (snapshot.data ?? [])
                  .where(
                    (o) => _filter != null
                        ? o.status == _filter
                        : (_multiFilter == null ||
                              _multiFilter!.contains(o.status)),
                  )
                  .toList();
              if (orders.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  90,
                ),
                itemCount: orders.length,
                itemBuilder: (context, index) => _buildOrderCard(orders[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final options = <String, OrderStatus?>{
      'All': null,
      'Payment Review': OrderStatus.paymentReview,
      'Pending': OrderStatus.pending,
      'Awaiting Payment': OrderStatus.awaitingPayment,
      'Confirmed': OrderStatus.confirmed,
      'Shipped': OrderStatus.shipped,
      'Delivered': OrderStatus.delivered,
      'Rejected': OrderStatus.paymentRejected,
      'Cancelled': OrderStatus.cancelled,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: options.entries.map((entry) {
            final isSelected = entry.value == null
                ? (_filter == null && _multiFilter == null)
                : _filter == entry.value;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(entry.key),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() {
                  _filter = entry.value;
                  _multiFilter = null;
                }),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OwnerOrderDetailScreen(orderId: order.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        padding: const EdgeInsets.all(AppSpacing.lg),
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                ),
                _buildStatusBadge(order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _customerNames[order.customerId] ?? 'Customer',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatDate(order.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Rs. ${order.total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2ECC71),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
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

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.receipt_1,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'No Orders',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Incoming customer orders will appear here',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

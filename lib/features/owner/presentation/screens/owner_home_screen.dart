import 'package:flutter/material.dart';

import 'package:groccery/core/models/order.dart';
import 'package:groccery/core/models/order_status.dart';
import 'package:groccery/core/models/product.dart';
import 'package:groccery/core/services/order_repository.dart';
import 'package:groccery/core/services/product_repository.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:groccery/features/owner/presentation/screens/owner_order_detail_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Owner Dashboard overview — at-a-glance stats + recent orders, so the
/// owner doesn't have to dig into each tab to see how the store is doing.
class OwnerHomeScreen extends StatefulWidget {
  /// Switches the dashboard shell to [tabIndex] (0=Dashboard, 1=Products,
  /// 2=Orders, 3=Profile), optionally pre-filtering the Orders tab so a
  /// stat card actually opens to the thing it's describing.
  final void Function(int tabIndex, {List<OrderStatus>? orderFilter})
  onNavigate;

  const OwnerHomeScreen({super.key, required this.onNavigate});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  final ProductRepository _productRepository = ProductRepository();
  final OrderRepository _orderRepository = OrderRepository();
  List<Product>? _products;
  Map<String, String> _customerNames = {};

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadCustomerDirectory();
  }

  Future<void> _loadProducts() async {
    final products = await _productRepository.fetchAllProducts();
    if (!mounted) return;
    setState(() => _products = products);
  }

  Future<void> _loadCustomerDirectory() async {
    final directory = await _orderRepository.fetchCustomerDirectory();
    if (!mounted) return;
    setState(() => _customerNames = directory);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Order>>(
      stream: _orderRepository.watchAllOrders(),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        return RefreshIndicator(
          onRefresh: () async => _loadProducts(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              90,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatGrid(orders),
                const SizedBox(height: AppSpacing.xxl),
                const Text(
                  'Recent Orders',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (orders.isEmpty)
                  Text(
                    'No orders yet.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontFamily: 'Poppins',
                    ),
                  )
                else
                  ...orders.take(5).map((o) => _buildRecentOrderTile(o)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatGrid(List<Order> orders) {
    final products = _products;
    final totalProducts = products?.length ?? 0;
    final activeProducts = products?.where((p) => p.isActive).length ?? 0;
    final paymentReviewCount = orders
        .where((o) => o.status == OrderStatus.paymentReview)
        .length;
    final pendingCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.pending ||
              o.status == OrderStatus.awaitingPayment,
        )
        .length;
    final activeOrdersCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.confirmed ||
              o.status == OrderStatus.shipped,
        )
        .length;
    final revenue = orders
        .where(
          (o) =>
              o.status == OrderStatus.confirmed ||
              o.status == OrderStatus.shipped ||
              o.status == OrderStatus.delivered,
        )
        .fold<double>(0, (sum, o) => sum + o.total);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.5,
      children: [
        if (paymentReviewCount > 0)
          _statCard(
            icon: Iconsax.tick_square,
            label: 'Awaiting Payment Review',
            value: '$paymentReviewCount',
            color: const Color(0xFF3498DB),
            highlight: true,
            onTap: () => widget.onNavigate(
              2,
              orderFilter: const [OrderStatus.paymentReview],
            ),
          )
        else
          _statCard(
            icon: Iconsax.box,
            label: 'Active Products',
            value: '$activeProducts / $totalProducts',
            color: AppColors.primary,
            onTap: () => widget.onNavigate(1),
          ),
        _statCard(
          icon: Iconsax.clock,
          label: 'Needs Action',
          value: '$pendingCount',
          color: const Color(0xFFF39C12),
          onTap: () => widget.onNavigate(
            2,
            orderFilter: const [
              OrderStatus.pending,
              OrderStatus.awaitingPayment,
            ],
          ),
        ),
        _statCard(
          icon: Iconsax.truck_fast,
          label: 'In Progress',
          value: '$activeOrdersCount',
          color: const Color(0xFF2ECC71),
          onTap: () => widget.onNavigate(
            2,
            orderFilter: const [OrderStatus.confirmed, OrderStatus.shipped],
          ),
        ),
        _statCard(
          icon: Iconsax.money,
          label: 'Revenue',
          value: 'Rs. ${revenue.toStringAsFixed(2)}',
          color: const Color(0xFF27AE60),
          onTap: () => widget.onNavigate(
            2,
            orderFilter: const [
              OrderStatus.confirmed,
              OrderStatus.shipped,
              OrderStatus.delivered,
            ],
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool highlight = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: highlight ? color.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
            border: highlight ? Border.all(color: color, width: 1.5) : null,
            boxShadow: highlight
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrderTile(Order order) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDecorations.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OwnerOrderDetailScreen(orderId: order.id),
            ),
          );
        },
        title: Text(
          '#${order.id.substring(0, 8).toUpperCase()} — ${_customerNames[order.customerId] ?? 'Customer'}',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Rs. ${order.total.toStringAsFixed(2)}',
          style: const TextStyle(fontFamily: 'Poppins'),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: order.status.color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            order.status.label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      ),
    );
  }
}

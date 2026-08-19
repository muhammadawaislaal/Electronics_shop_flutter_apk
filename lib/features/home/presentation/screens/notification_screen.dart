import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Notification Screen - Shows user notifications
/// Displays notification list with icons, titles, and timestamps
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Dummy notification data
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'icon': Iconsax.truck_fast,
      'iconColor': Color(0xFF2ECC71),
      'title': 'Order Delivered',
      'subtitle': 'Your order #ORD-001 has been delivered successfully',
      'time': '2 hours ago',
      'isRead': false,
    },
    {
      'id': '2',
      'icon': Iconsax.discount_shape,
      'iconColor': Color(0xFFF39C12),
      'title': 'Special Offer',
      'subtitle': 'Get 20% off on fresh fruits this weekend',
      'time': '5 hours ago',
      'isRead': false,
    },
    {
      'id': '3',
      'icon': Iconsax.shopping_cart,
      'iconColor': Color(0xFF3498DB),
      'title': 'Order Confirmed',
      'subtitle':
          'Your order #ORD-002 has been confirmed and is being prepared',
      'time': '1 day ago',
      'isRead': true,
    },
    {
      'id': '4',
      'icon': Iconsax.card,
      'iconColor': Color(0xFF9B59B6),
      'title': 'Payment Successful',
      'subtitle': 'Payment of Rs. 12740 received for order #ORD-001',
      'time': '2 days ago',
      'isRead': true,
    },
    {
      'id': '5',
      'icon': Iconsax.heart_copy,
      'iconColor': Color(0xFFE74C3C),
      'title': 'Wishlist Item Available',
      'subtitle': 'Fresh Organic Apples are now back in stock',
      'time': '3 days ago',
      'isRead': true,
    },
    {
      'id': '6',
      'icon': Iconsax.profile_circle,
      'iconColor': Color(0xFF34495E),
      'title': 'Welcome to Momin Store',
      'subtitle':
          'Thank you for joining us! Enjoy fresh groceries delivered to your door',
      'time': '1 week ago',
      'isRead': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: _notifications.isEmpty
          ? _buildEmptyState()
          : _buildNotificationsList(),
    );
  }

  /// Builds the app bar with clear all button
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Notifications',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
          fontFamily: 'Poppins',
        ),
      ),
      centerTitle: true,
      actions: [
        if (_notifications.isNotEmpty)
          TextButton(
            onPressed: _showClearAllDialog,
            child: const Text(
              'Clear All',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2ECC71),
                fontFamily: 'Poppins',
              ),
            ),
          ),
      ],
    );
  }

  /// Builds the notifications list
  Widget _buildNotificationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        return _buildNotificationTile(_notifications[index], index);
      },
    );
  }

  /// Builds a single notification tile
  Widget _buildNotificationTile(Map<String, dynamic> notification, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: notification['isRead'] ? Colors.white : const Color(0xFFF0FFF4),
        borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        border: Border.all(
          color: notification['isRead']
              ? AppColors.border
              : const Color(0xFF2ECC71).withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Dismissible(
        key: Key(notification['id']),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE74C3C),
            borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Iconsax.trash, color: Colors.white, size: 24),
        ),
        onDismissed: (direction) {
          setState(() {
            _notifications.removeAt(index);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notification deleted'),
              backgroundColor: Color(0xFF2ECC71),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: ListTile(
          contentPadding: const EdgeInsets.all(AppSpacing.lg),
          leading: _buildNotificationIcon(notification),
          title: Text(
            notification['title'],
            style: TextStyle(
              fontSize: 16,
              fontWeight: notification['isRead']
                  ? FontWeight.w500
                  : FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                notification['subtitle'],
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontFamily: 'Poppins',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                notification['time'],
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          onTap: () {
            if (!notification['isRead']) {
              setState(() {
                notification['isRead'] = true;
              });
            }
          },
        ),
      ),
    );
  }

  /// Builds the notification icon with circular background
  Widget _buildNotificationIcon(Map<String, dynamic> notification) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: notification['iconColor'].withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        notification['icon'],
        color: notification['iconColor'],
        size: 24,
      ),
    );
  }

  /// Shows clear all confirmation dialog
  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        ),
        title: const Text(
          'Clear All Notifications',
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
        ),
        content: const Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _notifications.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications cleared'),
                  backgroundColor: Color(0xFF2ECC71),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Clear All',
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

  /// Builds empty state when no notifications exist
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.notification,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'No Notifications',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'You\'re all caught up!\nWe\'ll notify you when something new happens.',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontFamily: 'Poppins',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

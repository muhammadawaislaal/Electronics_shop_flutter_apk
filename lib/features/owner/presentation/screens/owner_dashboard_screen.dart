import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'package:groccery/core/models/order_status.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/features/owner/presentation/screens/owner_home_screen.dart';
import 'package:groccery/features/owner/presentation/screens/owner_orders_screen.dart';
import 'package:groccery/features/owner/presentation/screens/owner_products_screen.dart';
import 'package:groccery/features/owner/presentation/screens/owner_profile_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Owner Dashboard shell — bottom-nav tabs for Dashboard, Products, Orders,
/// and Profile, mirroring the customer app's CurvedNavigationBar pattern.
class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;

  // Bumped every time a dashboard stat card sends the owner to a specific
  // Orders filter, so OwnerOrdersScreen gets a fresh Key (and therefore a
  // fresh initial filter) even if the same filter was requested before.
  // Left untouched when the owner just taps the Orders tab in the nav bar,
  // so their in-progress chip selection survives normal tab switching.
  int _ordersNavNonce = 0;
  List<OrderStatus>? _ordersFilter;

  static const _titles = [
    'Dashboard',
    'Manage Products',
    'Manage Orders',
    'Profile',
  ];

  void _navigateTo(int tabIndex, {List<OrderStatus>? orderFilter}) {
    setState(() {
      _selectedIndex = tabIndex;
      if (orderFilter != null) {
        _ordersFilter = orderFilter;
        _ordersNavNonce++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OwnerHomeScreen(onNavigate: _navigateTo),
      const OwnerProductsScreen(),
      OwnerOrdersScreen(
        key: ValueKey(_ordersNavNonce),
        initialStatusFilter: _ordersFilter,
      ),
      const OwnerProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      extendBody: true,
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF2ECC71),
        animationDuration: const Duration(milliseconds: 300),
        height: 60.0,
        items: const [
          Icon(Iconsax.category, size: 26, color: Colors.white),
          Icon(Iconsax.box, size: 26, color: Colors.white),
          Icon(Iconsax.receipt_1, size: 26, color: Colors.white),
          Icon(Iconsax.profile_circle, size: 26, color: Colors.white),
        ],
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';

import 'package:groccery/features/auth/presentation/providers/auth_provider.dart';
import 'package:groccery/features/home/presentation/providers/display_preferences_provider.dart';
import 'package:groccery/features/home/presentation/screens/favorites_screen.dart';
import 'package:groccery/features/home/presentation/screens/payment_screen.dart';
import 'package:groccery/features/home/presentation/screens/my_orders_screen.dart';
import 'package:groccery/features/home/presentation/screens/notification_screen.dart';
import 'package:groccery/features/home/presentation/screens/about_me_screen.dart';
import 'package:groccery/features/auth/presentation/screens/welcome_screen.dart';
import 'package:groccery/features/home/presentation/screens/my_addresses_screen.dart';
import 'package:groccery/features/home/presentation/screens/help_support_screen.dart';
import 'package:groccery/features/home/presentation/screens/privacy_policy_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Profile Screen - User account and settings
/// Shows user profile information and menu options with navigation
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthProvider>().profile;
    final displayPrefs = context.watch<DisplayPreferencesProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(
            bottom:
                0, // Removed outer padding since ListView has its own bottom padding
          ), // Allow ListView to handle its own padding
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),

              // Profile header
              _buildProfileHeader(
                profile?.fullName ?? 'Customer',
                profile?.email ?? '',
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Menu items
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      20.0,
                      20.0,
                      20.0,
                      100.0,
                    ), // Extra bottom padding for navigation bar
                    children: [
                      _buildMenuItem(
                        icon: Iconsax.user,
                        title: 'About me',
                        onTap: () => _handleNavigation(context, 'About me'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.shopping_bag,
                        title: 'My Orders',
                        onTap: () => _handleNavigation(context, 'My Orders'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.heart,
                        title: 'My Favorites',
                        onTap: () => _handleNavigation(context, 'My Favorites'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.location,
                        title: 'My Address',
                        onTap: () => _handleNavigation(context, 'My Address'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.card,
                        title: 'Credit Cards',
                        onTap: () => _handleNavigation(context, 'Credit Cards'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.notification,
                        title: 'Notifications',
                        onTap: () =>
                            _handleNavigation(context, 'Notifications'),
                      ),
                      _buildUrduToggle(context, displayPrefs),
                      _buildMenuItem(
                        icon: Iconsax.message_question,
                        title: 'Help & Support',
                        onTap: () =>
                            _handleNavigation(context, 'Help & Support'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.shield_tick,
                        title: 'Privacy Policy',
                        onTap: () =>
                            _handleNavigation(context, 'Privacy Policy'),
                      ),
                      _buildMenuItem(
                        icon: Iconsax.logout,
                        title: 'Sign out',
                        onTap: () => _showSignOutDialog(context),
                        showArrow: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the profile header with avatar and user info
  Widget _buildProfileHeader(String name, String email) {
    return Column(
      children: [
        // Profile avatar
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.buttonPrimary, width: 3),
            image: const DecorationImage(
              image: AssetImage(
                'assets/images/Woman_buying_food login page.jpg',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // User name
        Text(
          name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // User email
        Text(
          email,
          style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  /// Handles navigation based on menu item title
  /// Navigates to appropriate screens with smooth transitions
  void _handleNavigation(BuildContext context, String title) {
    try {
      switch (title) {
        case 'About me':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AboutMeScreen()),
          );
          break;

        case 'My Orders':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
          );
          break;

        case 'My Favorites':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FavoritesScreen()),
          );
          break;

        case 'My Address':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyAddressesScreen()),
          );
          break;

        case 'Credit Cards':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PaymentScreen()),
          );
          break;

        case 'Notifications':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NotificationScreen()),
          );
          break;

        case 'Help & Support':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
          );
          break;

        case 'Privacy Policy':
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PrivacyPolicyScreen(),
            ),
          );
          break;

        default:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title navigation not implemented'),
              backgroundColor: AppColors.textSecondary,
            ),
          );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error navigating to $title'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Builds a menu item with InkWell for tap feedback
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.sm,
            ),
            child: Row(
              children: [
                // Icon with light green background
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.buttonPrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusSmall,
                    ),
                  ),
                  child: Icon(icon, color: AppColors.buttonPrimary, size: 22),
                ),

                const SizedBox(width: AppSpacing.lg),

                // Title
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),

                // Arrow icon (hidden for Sign out)
                if (showArrow)
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Menu item with a switch for toggling Urdu product names, instead of
  /// the usual tap-to-navigate arrow.
  Widget _buildUrduToggle(
    BuildContext context,
    DisplayPreferencesProvider displayPrefs,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.buttonPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDecorations.radiusSmall),
              ),
              child: const Icon(
                Iconsax.translate,
                color: AppColors.buttonPrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            const Expanded(
              child: Text(
                'Show Urdu Product Names',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            Switch(
              value: displayPrefs.showUrduNames,
              activeThumbColor: AppColors.buttonPrimary,
              onChanged: (value) => displayPrefs.setShowUrduNames(value),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows sign out confirmation dialog
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDecorations.radiusLarge),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
        ),
        content: const Text(
          'Are you sure you want to sign out? You will need to log in again to access your account.',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;

              // Navigate to WelcomeScreen and clear all routes
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                (route) => false,
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Signed out successfully',
                    style: TextStyle(fontFamily: 'Poppins'),
                  ),
                  backgroundColor: AppColors.buttonPrimary,
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppColors.buttonPrimary,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

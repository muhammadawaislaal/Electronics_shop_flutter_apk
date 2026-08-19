import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:groccery/core/models/user_role.dart';
import 'package:groccery/features/auth/presentation/providers/auth_provider.dart';
import 'package:groccery/features/auth/presentation/screens/welcome_screen.dart';
import 'package:groccery/features/home/presentation/screens/home_screen.dart';
import 'package:groccery/features/onboarding/presentation/screens/set_location_screen.dart';
import 'package:groccery/features/owner/presentation/screens/owner_dashboard_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Branded startup screen. Restores any existing Supabase session, then
/// routes to: onboarding (first run only) -> role selection, or straight
/// to the correct dashboard if the user is already logged in.
class SplashScreen extends StatefulWidget {
  final bool isOnboardingCompleted;

  const SplashScreen({super.key, required this.isOnboardingCompleted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decideNavigation());
  }

  Future<void> _decideNavigation() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.restoreSession();
    if (!mounted) return;

    Widget destination;
    if (!widget.isOnboardingCompleted) {
      destination = const SetLocationScreen();
    } else if (authProvider.isLoggedIn) {
      destination = authProvider.currentRole == UserRole.owner
          ? const OwnerDashboardScreen()
          : const HomeScreen();
    } else {
      destination = const WelcomeScreen();
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => destination),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2ECC71),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen background image (bundled asset — farmer with
          // freshly harvested produce)
          Image.asset(
            'assets/images/farmer_harvest.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),

          // Dark-to-brand gradient overlay for legibility
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1B5E20).withValues(alpha: 0.75),
                  const Color(0xFF2ECC71).withValues(alpha: 0.85),
                ],
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/momin_logo.png',
                    width: 180,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Iconsax.shopping_bag,
                      size: 96,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

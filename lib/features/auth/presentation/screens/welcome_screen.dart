import 'package:flutter/material.dart';
import 'package:groccery/core/models/user_role.dart';
import 'package:groccery/features/auth/presentation/screens/login_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Role Selection Screen - Momin Store
/// Purpose: Branding + choosing which role to log in as (Owner or Customer).
/// Reuses the same visual background/branding as the original welcome screen.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full-screen background image
          Positioned.fill(
            child: Hero(
              tag: 'auth_background',
              child: Image.asset(
                'assets/images/farm_basket_handoff.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Sophisticated multi-layer gradient overlay for depth and professionalism
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    // Subtle dark tint at top
                    Colors.black.withValues(alpha: 0.25),
                    // Transparent middle for image visibility
                    Colors.black.withValues(alpha: 0.15),
                    // Stronger gradient at bottom for text contrast
                    Colors.black.withValues(alpha: 0.5),
                    Colors.black.withValues(alpha: 0.75),
                  ],
                  stops: const [0.0, 0.3, 0.7, 1.0],
                ),
              ),
            ),
          ),

          // Additional radial gradient for center focus and depth
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.2),
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
          ),

          // Subtle green tint overlay for brand consistency
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2ECC71).withValues(alpha: 0.08),
                    Colors.transparent,
                    const Color(0xFF2ECC71).withValues(alpha: 0.12),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Content: Logo, Tagline, and Buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // App Logo
                  _buildLogo(),

                  const SizedBox(height: 24),

                  // Tagline
                  _buildTagline(),

                  const Spacer(flex: 3),

                  // Login as Customer (Filled Green)
                  _buildRoleButton(
                    context,
                    label: 'Login as Customer',
                    filled: true,
                    role: UserRole.customer,
                  ),

                  const SizedBox(height: 16),

                  // Login as Owner (Outlined White)
                  _buildRoleButton(
                    context,
                    label: 'Login as Owner',
                    filled: false,
                    role: UserRole.owner,
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the app logo
  Widget _buildLogo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        'assets/images/momin_logo.png',
        width: 160,
        errorBuilder: (context, error, stackTrace) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: const Icon(
            Iconsax.shopping_bag,
            size: 80,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Builds the tagline (the "Momin Store" name itself is already part of
  /// the logo image, so this is just the supporting subtitle).
  Widget _buildTagline() {
    return Column(
      children: [
        Text(
          'Fresh Groceries at your Doorstep',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.95),
            fontFamily: 'Poppins',
            letterSpacing: 0.3,
            shadows: const [
              Shadow(
                color: Colors.black45,
                offset: Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Builds a role selection button (Login as Owner / Login as Customer).
  Widget _buildRoleButton(
    BuildContext context, {
    required String label,
    required bool filled,
    required UserRole role,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF2ECC71) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: filled ? null : Border.all(color: Colors.white, width: 2),
        boxShadow: filled
            ? [
                BoxShadow(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LoginScreen(role: role)),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Poppins',
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

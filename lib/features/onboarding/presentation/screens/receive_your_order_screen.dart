import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:groccery/features/auth/presentation/screens/welcome_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Third and final onboarding screen - Receive Your Order
/// Pixel-perfect match to the design screenshot
/// Shows delivery illustration, title, description, progress bar (3/3), and Get Started button
class ReceiveYourOrderScreen extends StatelessWidget {
  const ReceiveYourOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Section (Image): 50% of screen - flex: 5
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Center(child: _buildImage()),
              ),
            ),

            // Middle Section (Text): 30% of screen - flex: 3
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 16),
                    _buildDescription(),
                  ],
                ),
              ),
            ),

            // Bottom Section (Navigation): 20% of screen - flex: 2
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildProgressBar(),
                    const SizedBox(height: 24),
                    _buildButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the main delivery illustration image - centered and proportional
  Widget _buildImage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = MediaQuery.of(context).size.height;
        final imageHeight = screenHeight * 0.45; // 45% of screen height

        return SizedBox(
          height: imageHeight,
          child: Image.asset(
            'assets/images/onboarding three receive.png',
            fit: BoxFit.contain,
            // Fallback if image not found
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Iconsax.truck_fast,
                    size: 80,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Builds the title text - professional typography
  Widget _buildTitle() {
    return const Text(
      'Receive Your Order',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D2D2D),
        letterSpacing: -0.5,
        height: 1.2,
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Builds the description text - balanced and readable
  Widget _buildDescription() {
    return const Text(
      'Congratulations! Your order will be at your door as fast as we could',
      style: TextStyle(
        fontSize: 16,
        color: Color(0xFF757575),
        height: 1.5,
        letterSpacing: 0.1,
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Builds the progress bar - professional design
  Widget _buildProgressBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  /// Builds the Get Started button. There's no Skip here — this is already
  /// the last onboarding screen, so a Skip button doing the same thing as
  /// Get Started would just be confusing.
  Widget _buildButtons(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50),
          borderRadius: BorderRadius.circular(24),
        ),
        child: TextButton(
          onPressed: () async {
            final provider = Provider.of<OnboardingProvider>(
              context,
              listen: false,
            );
            await provider.completeOnboarding();
            if (!context.mounted) return;

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
            );
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            minimumSize: const Size(double.infinity, 48),
          ),
          child: const Text(
            'Get Started',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

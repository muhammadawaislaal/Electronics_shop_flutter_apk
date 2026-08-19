import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:groccery/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:groccery/features/onboarding/presentation/screens/make_your_order_screen.dart';
import 'package:groccery/features/onboarding/presentation/screens/receive_your_order_screen.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// First onboarding screen - Set Your Location
/// Pixel-perfect match to the design screenshot
class SetLocationScreen extends StatelessWidget {
  const SetLocationScreen({super.key});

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
                    _buildNavigationButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the main illustration image - centered and proportional
  Widget _buildImage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = MediaQuery.of(context).size.height;
        final imageHeight = screenHeight * 0.45; // 45% of screen height

        return SizedBox(
          height: imageHeight,
          child: Image.asset(
            'assets/images/onboarding_location.png',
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
                    Iconsax.location,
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
      'Set Your Location',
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
      'Allow the app to access your current location and choose anything you want from the store.',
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
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  /// Builds the navigation buttons - professional styling
  Widget _buildNavigationButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Skip button - subtle and clean
        TextButton(
          onPressed: () {
            final provider = Provider.of<OnboardingProvider>(
              context,
              listen: false,
            );
            provider.skipToEnd();

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ReceiveYourOrderScreen(),
              ),
            );
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            minimumSize: const Size(80, 48),
          ),
          child: const Text(
            'Skip',
            style: TextStyle(
              color: Color(0xFF9E9E9E),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // Next button - prominent and engaging
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50),
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextButton(
            onPressed: () {
              final provider = Provider.of<OnboardingProvider>(
                context,
                listen: false,
              );
              provider.nextPage();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const MakeYourOrderScreen(),
                ),
              );
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              minimumSize: const Size(100, 48),
            ),
            child: const Text(
              'Next',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

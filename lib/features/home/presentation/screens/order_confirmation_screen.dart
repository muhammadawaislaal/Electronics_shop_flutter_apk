import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_colors.dart';
import 'package:groccery/core/theme/app_decorations.dart';
import 'package:groccery/core/theme/app_spacing.dart';
import 'dart:math' as math;
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Order Confirmation Screen - Shows successful order placement
/// Displays order confirmation with success message and decorative animation
class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({super.key});

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Animated success icon with decorative elements
              SizedBox(
                width: 300,
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Animated decorative elements
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Stack(
                          children: [
                            // Green circles
                            _buildDecorativeCircle(
                              angle: _controller.value * 2 * math.pi,
                              radius: 100,
                              size: 20,
                              color: const Color(
                                0xFF4CAF50,
                              ).withValues(alpha: 0.3),
                            ),
                            _buildDecorativeCircle(
                              angle:
                                  _controller.value * 2 * math.pi + math.pi / 3,
                              radius: 120,
                              size: 15,
                              color: const Color(
                                0xFF4CAF50,
                              ).withValues(alpha: 0.5),
                            ),
                            _buildDecorativeCircle(
                              angle:
                                  _controller.value * 2 * math.pi +
                                  2 * math.pi / 3,
                              radius: 90,
                              size: 25,
                              color: const Color(
                                0xFF4CAF50,
                              ).withValues(alpha: 0.4),
                            ),
                            _buildDecorativeCircle(
                              angle: _controller.value * 2 * math.pi + math.pi,
                              radius: 110,
                              size: 18,
                              color: const Color(
                                0xFF4CAF50,
                              ).withValues(alpha: 0.6),
                            ),

                            // Green stars
                            _buildDecorativeStar(
                              angle:
                                  _controller.value * 2 * math.pi + math.pi / 4,
                              radius: 95,
                              size: 16,
                            ),
                            _buildDecorativeStar(
                              angle:
                                  _controller.value * 2 * math.pi +
                                  3 * math.pi / 4,
                              radius: 115,
                              size: 14,
                            ),
                            _buildDecorativeStar(
                              angle:
                                  _controller.value * 2 * math.pi +
                                  5 * math.pi / 4,
                              radius: 105,
                              size: 18,
                            ),
                          ],
                        );
                      },
                    ),

                    // Center success icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Iconsax.tick_circle,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Success title
              const Text(
                'Your Order Successfully',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.lg),

              // Success message
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Thank you for placing your order! Our team is now preparing your grocery items with utmost care. They will be packed and delivered to you shortly.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const Spacer(),

              // Return Back button - Green
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(
                    AppDecorations.radiusLarge,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // Navigate back to home screen (pop all routes)
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    borderRadius: BorderRadius.circular(
                      AppDecorations.radiusLarge,
                    ),
                    child: const Center(
                      child: Text(
                        'Return Back',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a decorative circle
  Widget _buildDecorativeCircle({
    required double angle,
    required double radius,
    required double size,
    required Color color,
  }) {
    final x = radius * math.cos(angle);
    final y = radius * math.sin(angle);

    return Positioned(
      left: 150 + x - size / 2,
      top: 150 + y - size / 2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }

  /// Builds a decorative star
  Widget _buildDecorativeStar({
    required double angle,
    required double radius,
    required double size,
  }) {
    final x = radius * math.cos(angle);
    final y = radius * math.sin(angle);

    return Positioned(
      left: 150 + x - size / 2,
      top: 150 + y - size / 2,
      child: Icon(
        Iconsax.star_copy,
        size: size,
        color: AppColors.buttonPrimary.withValues(alpha: 0.6),
      ),
    );
  }
}

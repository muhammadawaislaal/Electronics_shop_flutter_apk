import 'package:flutter/material.dart';

/// Custom progress indicator widget for onboarding screens
/// Displays three horizontal segments showing the current progress through the onboarding flow
class OnboardingProgressIndicator extends StatelessWidget {
  /// The current active page index (0, 1, or 2)
  final int currentPage;

  const OnboardingProgressIndicator({super.key, required this.currentPage});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // First segment - active on all pages
        _buildSegment(isActive: currentPage >= 0),
        const SizedBox(width: 8),
        // Second segment - active on page 1 and 2
        _buildSegment(isActive: currentPage >= 1),
        const SizedBox(width: 8),
        // Third segment - active only on page 2
        _buildSegment(isActive: currentPage >= 2),
      ],
    );
  }

  /// Builds a single progress segment
  ///
  /// [isActive] - Whether this segment should be highlighted (orange) or not (gray)
  Widget _buildSegment({required bool isActive}) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        // Green color when active, light gray when inactive
        color: isActive ? const Color(0xFF4CAF50) : Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

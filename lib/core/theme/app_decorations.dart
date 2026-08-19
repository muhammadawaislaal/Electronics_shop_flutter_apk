import 'package:flutter/material.dart';
import 'package:groccery/core/theme/app_colors.dart';

/// App-wide decoration constants
/// Centralized decoration definitions for consistent styling
class AppDecorations {
  // Private constructor to prevent instantiation
  AppDecorations._();

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusRound = 30.0;

  // Shadows
  static List<BoxShadow> shadowLight = [
    BoxShadow(
      color: AppColors.shadow,
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowDark = [
    BoxShadow(
      color: AppColors.shadowDark,
      blurRadius: 15,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> shadowPrimary = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.3),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // Card Decoration
  static BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(radiusLarge),
    boxShadow: shadowLight,
  );

  // Input Field Decoration
  static BoxDecoration inputDecoration = BoxDecoration(
    color: AppColors.backgroundWhite,
    borderRadius: BorderRadius.circular(radiusMedium),
    boxShadow: shadowLight,
  );

  // Button Decoration
  static BoxDecoration primaryButtonDecoration = BoxDecoration(
    gradient: AppColors.primaryGradient,
    borderRadius: BorderRadius.circular(radiusLarge),
    boxShadow: shadowPrimary,
  );

  static BoxDecoration whiteButtonDecoration = BoxDecoration(
    color: AppColors.backgroundWhite,
    borderRadius: BorderRadius.circular(radiusLarge),
    boxShadow: shadowLight,
  );

  // Container Decorations
  static BoxDecoration roundedContainer = BoxDecoration(
    color: AppColors.backgroundWhite,
    borderRadius: BorderRadius.circular(radiusRound),
  );

  static BoxDecoration topRoundedContainer = const BoxDecoration(
    color: AppColors.background,
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(radiusRound),
      topRight: Radius.circular(radiusRound),
    ),
  );

  // Category Circle Decoration
  static BoxDecoration categoryCircle(Color color) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.15),
      shape: BoxShape.circle,
    );
  }

  // Back Button Decoration
  static BoxDecoration backButtonDecoration = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.9),
    borderRadius: BorderRadius.circular(radiusMedium),
  );

  // Favorite Button Decoration
  static BoxDecoration favoriteButtonDecoration = BoxDecoration(
    color: Colors.white,
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
    ],
  );

  // Badge Decoration
  static BoxDecoration badgeDecoration = BoxDecoration(
    color: AppColors.error,
    borderRadius: BorderRadius.circular(4),
  );
}

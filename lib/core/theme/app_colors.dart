import 'package:flutter/material.dart';

/// App-wide color constants
/// Centralized color definitions for consistent theming across the app
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary Colors - Green theme for buttons and accents
  static const Color primary = Color(0xFF4CAF50); // Green
  static const Color primaryLight = Color(0xFF66BB6A); // Light Green
  static const Color primaryDark = Color(0xFF388E3C); // Dark Green

  // Button Colors - Green
  static const Color buttonPrimary = Color(0xFF4CAF50); // Green button
  static const Color buttonPrimaryLight = Color(0xFF66BB6A); // Light Green

  // Secondary Colors
  static const Color secondary = Color(0xFF8BC34A); // Light Green accent
  static const Color accent = Color(0xFF4CAF50); // Green accent

  // Background Colors
  static const Color background = Color(0xFFF5F5F5); // Light grey
  static const Color backgroundWhite = Color(0xFFFFFFFF); // White
  static const Color cardBackground = Color(0xFFFFFFFF); // White for cards

  // Text Colors
  static const Color textPrimary = Color(0xFF000000); // Black
  static const Color textSecondary = Color(0xFF808080); // Grey
  static const Color textLight = Color(0xFFB0B0B0); // Light grey
  static const Color textHint = Color(0xFFB0B0B0); // Hint text

  // Border & Divider Colors
  static const Color border = Color(0xFFE0E0E0); // Light grey border
  static const Color divider = Color(0xFFE0E0E0); // Divider

  // Status Colors
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color error = Color(0xFFE53935); // Red
  static const Color warning = Color(0xFFFFC107); // Yellow
  static const Color info = Color(0xFF2196F3); // Blue

  // Shadow Colors
  static Color shadow = Colors.black.withValues(alpha: 0.05);
  static Color shadowMedium = Colors.black.withValues(alpha: 0.08);
  static Color shadowDark = Colors.black.withValues(alpha: 0.1);

  // Overlay Colors
  static Color overlay = Colors.black.withValues(alpha: 0.3);
  static Color overlayLight = Colors.black.withValues(alpha: 0.1);

  // Social Media Colors
  static const Color google = Color(0xFF000000); // Black for Google
  static const Color facebook = Color(0xFF000000); // Black for Facebook

  // Bottom Navigation
  static const Color bottomNavActive = Color(0xFF4CAF50); // Green (was Orange)
  static const Color bottomNavInactive = Color(0xFF808080); // Grey

  // Category Colors
  static const Color categoryVegetables = Color(0xFF4CAF50); // Green
  static const Color categoryFruits = Color(0xFFE53935); // Red
  static const Color categoryBeverages = Color(0xFFFF9800); // Orange
  static const Color categoryGrocery = Color(0xFFE53935); // Red
  static const Color categoryOil = Color(0xFFFFC107); // Yellow

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF4CAF50),
      Color(0xFF66BB6A),
    ], // Green gradient (was Orange)
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient darkOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.black.withValues(alpha: 0.3), Colors.transparent],
  );
}

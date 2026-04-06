import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors - Green theme representing agriculture and growth
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primary = primaryGreen; // Alias for backward compatibility
  static const Color lightGreen = Color(0xFF66BB6A);
  static const Color darkGreen = Color(0xFF1B5E20);

  // Secondary Colors - Orange for highlights and calls to action
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color lightOrange = Color(0xFFFFCC02);
  static const Color darkOrange = Color(0xFFE65100);

  // Background Colors
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceColor = Color(0xFFFAFAFA);

  // Text Colors
  static const Color primaryText = Color(0xFF212121);
  static const Color secondaryText = Color(0xFF757575);
  static const Color hintText = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Portal Specific Colors
  static const Color meebhoomiColor = Color(0xFF1976D2);
  static const Color pmKisanColor = Color(0xFF388E3C);
  static const Color pmfbyColor = Color(0xFFFF8F00);
  static const Color apaimsColor = Color(0xFF00695C);

  // Difficulty Level Colors
  static const Color easyColor = Color(0xFF4CAF50);
  static const Color mediumColor = Color(0xFFFF9800);
  static const Color hardColor = Color(0xFFF44336);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGreen, lightGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentOrange, lightOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);

  // Helper method to get portal color by portal ID
  static Color getPortalColor(String portalId) {
    switch (portalId.toLowerCase()) {
      case 'meebhoomi':
        return meebhoomiColor;
      case 'pmkisan':
        return pmKisanColor;
      case 'pmfby':
        return pmfbyColor;
      case 'apaims':
        return apaimsColor;
      default:
        return primaryGreen;
    }
  }

  // Helper method to get difficulty color
  static Color getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return easyColor;
      case 'medium':
        return mediumColor;
      case 'hard':
        return hardColor;
      default:
        return mediumColor;
    }
  }
}

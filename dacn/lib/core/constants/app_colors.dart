import 'package:flutter/material.dart';

class AppColors {
  // Primary colors - Material 3 KidTime Theme
  static const Color primaryBlue = Color(0xFF4F9AFF); // #4F9AFF
  static const Color primaryBlueLight = Color(0xFF7BB3FF);
  static const Color primaryBlueDark = Color(0xFF2E7FD9);

  // Secondary colors
  static const Color secondaryOrange = Color(0xFFFFA84F); // #FFA84F
  static const Color secondaryOrangeLight = Color(0xFFFFC085);
  static const Color secondaryOrangeDark = Color(0xFFFF8A1A);

  // Background colors
  static const Color backgroundLight = Color(0xFFF5F8FF); // #F5F8FF
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFFFFFFF);

  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Accent colors
  static const Color accentGreen = Color(0xFF52C41A);
  static const Color accentPink = Color(0xFFE91E63);
  static const Color accentPurple = Color(0xFF9C27B0);
  static const Color accentYellow = Color(0xFFFFD700);

  // Status colors
  static const Color success = Color(0xFF52C41A);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF5222D);
  static const Color info = Color(0xFF1890FF);

  // Mood colors - Cute & Friendly
  static const Color moodHappy = Color(0xFFFFD700);
  static const Color moodSad = Color(0xFF87CEEB);
  static const Color moodAngry = Color(0xFFFF4500);
  static const Color moodExcited = Color(0xFFFF69B4);
  static const Color moodCalm = Color(0xFF98D8C8);
  static const Color moodTired = Color(0xFFD3D3D3);
  static const Color moodAnxious = Color(0xFF9370DB);

  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryBlueLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondaryOrange, secondaryOrangeLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F8FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}


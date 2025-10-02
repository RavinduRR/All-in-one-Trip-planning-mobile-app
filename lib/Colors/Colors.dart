import 'package:flutter/material.dart';

class AppColors {
  // These will be dynamically set by the theme provider
  static Color get transparent => const Color.fromARGB(120, 255, 255, 255);
  static Color get solidWhite => const Color.fromARGB(255, 255, 255, 255);

  // Primary Colors
  static const Color primaryColor = Color.fromARGB(188, 1, 21, 64);
  static const Color primaryLightColor = Color.fromARGB(100, 1, 76, 252);
  static const Color primaryDarkColor = Color.fromARGB(255, 0, 12, 41);

  // Secondary Colors
  static const Color secondaryColor = Color(0xFF40897F);
  static const Color secondaryLightColor = Color.fromARGB(255, 115, 250, 232);
  static const Color secondaryDarkColor = Color.fromARGB(255, 33, 70, 65);

  // Background Colors
  static const Color backgroundColor = Color.fromARGB(155, 5, 97, 2);
  static const Color surfaceColor = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimaryColor = Color(0xFF212121);
  static const Color textSecondaryColor = Color(0xFF757575);
  static const Color textLightColor = Color(0xFFBDBDBD);

  // Status Colors
  static const Color successColor = Color(0xFF4CAF50);
  static const Color errorColor = Color(0xFFE53935);
  static const Color warningColor = Color(0xFFFFA726);
  static const Color infoColor = Color(0xFF29B6F6);

  // Border and Divider Colors
  static const Color borderColor = Color(0xFFE0E0E0);
  static const Color dividerColor = Color(0xFFBDBDBD);
}

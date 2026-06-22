import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary gradient colors (used across the whole app)
  static const Color gradientTopLeft = Color(0xFF1A5F6A);
  static const Color gradientMiddle = Color(0xFF2E9B9B);
  static const Color gradientBottomRight = Color(0xFFF0F4F4);

  // Primary brand color
  static const Color primary = Color(0xFF2E9B9B);
  static const Color primaryDark = Color(0xFF1A5F6A);
  static const Color primaryLight = Color(0xFF4DC8C8);

  // Accent
  static const Color accent = Color(0xFF00D4D4);

  // Neutral
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF0F4F4);
  static const Color darkText = Color(0xFF1E3A40);       // slightly lighter than pure dark
  static const Color subtitleText = Color(0xFF4A8A94);   // lighter teal-gray, more visible

  // Gradient definition (reused everywhere)
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      gradientTopLeft,
      gradientMiddle,
      gradientBottomRight,
    ],
    stops: [0.0, 0.45, 1.0],
  );
}

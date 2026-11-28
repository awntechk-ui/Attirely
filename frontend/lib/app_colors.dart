
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // BRAND COLORS
  static const Color burgundy = Color(0xFF8E2945);
  static const Color darkBurgundy = Color(0xFF4C1026);
  static const Color gold = Color(0xFFE9D8B0);
  static const Color cream = Color(0xFFFFFCF8);

  // ADDITIONAL BRAND SHADES
  static const Color gradientMiddle = Color(0xFF64172F);
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // BRAND GRADIENT
  static const LinearGradient topGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      darkBurgundy,
      gradientMiddle,
      darkBurgundy,
    ],
  );
}

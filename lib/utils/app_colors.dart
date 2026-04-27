import 'package:flutter/material.dart';

class AppColors {
  //  Primary Brand Colors
  static const Color primary = Color(0xFF0B1C2C); // Deep Navy Blue
  static const Color secondary = Color(0xFFD4AF37); // Premium Gold

  //  Accent (for highlights, buttons, icons)
  static const Color accent = secondary;

  //  Background Variants
  static const Color background = primary;
  static const Color surface = Color(0xFF1A1A1A); // Dark Gray

  //  Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF); // White
  static const Color textSecondary = Color(0xFFE5E5E5); // Soft White
  static const Color textMuted = Color(0xFF1A1A1A); // Dark Gray (for light bg)

  //  Basic
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF0D0D0D);
}

class AppGradients {
  static const LinearGradient goldGradient = LinearGradient(
    colors: [
      Color(0xFFF5D77A), // Light Gold
      Color(0xFFD4AF37), // Mid Gold
      Color(0xFF8C6B1F), // Dark Gold
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
import 'package:flutter/material.dart';

class AppColors {
  // Primary Aquatic Palette
  static const Color primaryOcean = Color(0xFF0F2027);
  static const Color secondaryOcean = Color(0xFF203A43);
  static const Color accentOcean = Color(0xFF2C5364);

  // Vibrant Accents
  static const Color cyanGlow = Color(0xFF00F2FE);
  static const Color blueGlow = Color(0xFF4FACFE);
  static const Color deepPurple = Color(0xFF6A11CB);

  // UI Elements
  static const Color glassWhite = Color(0x26FFFFFF); // 15% White
  static const Color glassBorder = Color(0x4DFFFFFF); // 30% White
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xB3FFFFFF); // 70% White

  // Gradients
  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryOcean, secondaryOcean, accentOcean],
  );

  static const LinearGradient actionGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [cyanGlow, blueGlow],
  );
}

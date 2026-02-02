import 'package:flutter/material.dart';

class AppColors {
  // User's Palette
  // 007F5F - Deep Emerald
  // 2B9348 - Jungle Green
  // 55A630 - Kelly Green
  // 80B918 - Apple Green
  // AACC00 - (Interpolated? User gave BFD200)
  // BFD200 - Lime
  // D4D700 - (Interpolated?)
  // EEEF20 - Yellow
  // 2dc653 - Bright Green

  // Primary
  static const Color primary = Color(0xFF007F5F); // Darkest Green from list
  static const Color onPrimary = Colors.white;
  static const Color primaryContainer = Color(0xFF2B9348); // Next darkest
  static const Color onPrimaryContainer = Colors.white;

  // Secondary
  static const Color secondary = Color(0xFF55A630);
  static const Color onSecondary = Colors.white;
  static const Color secondaryContainer = Color(0xFF80B918);
  static const Color onSecondaryContainer = Color(0xFF1a2e05);

  // Accents
  static const Color accent = Color(0xFFEEEF20); // Bright Yellow
  static const Color onAccent = Color(0xFF007F5F);
  static const Color lime = Color(0xFFBFD200);

  // Backgrounds
  // Using a very light tint for background to keep it clean, or White.
  // User didn't give a "white", but pure colors for background would be overwhelming.
  static const Color background = Color(0xFFF1F8E9); // Light Green 50
  static const Color surface = Color.fromARGB(255, 219, 238, 110);
  static const Color surfaceVariant = Color(0xFFE8F5E9);

  // Text
  static const Color textHeading = Color.fromARGB(255, 1, 102, 47); // Primary
  static const Color textBody = Color(0xFF1B3A2B); // Darker variant for reading
  static const Color textLight = Color.fromARGB(255, 43, 66, 32);

  // States
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2dc653); // Bright green from list
  static const Color warning = Color(0xFFEEEF20); // Yellow from list

  // Gamification
  static const Color treeHealthy = Color(0xFF2B9348);
  static const Color treeWithered = Color(0xFF8D6E63);
}

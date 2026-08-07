import 'package:flutter/material.dart';

/// Colors ported 1:1 from `res/values/colors.xml` in the original Android app,
/// so the Flutter rewrite keeps the same neon / glassmorphism dark identity.
class AppColors {
  AppColors._();

  // Core background
  static const bgDark = Color(0xFF030712);
  static const bgDarkCard = Color(0xFF0F172A);
  static const bgDarkSurface = Color(0xFF1E293B);

  // Neon accents
  static const neonPurple = Color(0xFFA855F7);
  static const neonBlue = Color(0xFF3B82F6);
  static const neonCyan = Color(0xFF06B6D4);
  static const neonGreen = Color(0xFF10B981);
  static const neonRed = Color(0xFFEF4444);
  static const neonGold = Color(0xFFEAB308);
  static const neonPink = Color(0xFFEC4899);

  // Glassmorphism
  static const glassBg = Color(0x1AFFFFFF);
  static const glassBgLight = Color(0x0DFFFFFF);
  static const glassStroke = Color(0x33FFFFFF);
  static const glassCard = Color(0xFF121826);

  // Text
  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  // Sentiment (bullish/bearish, deep emerald style)
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF064E3B);
  static const lightRed = Color(0xFFFCA5A5);
  static const lightGreen = Color(0xFF0D9488);
  static const darkGreenBlue = Color(0xFF022C22);
  static const sentimentBullishBorder = Color(0xFF2DD4BF);
  static const sentimentBearishBorder = Color(0xFFEF4444);

  // Gradients
  static const gradPurpleStart = neonPurple;
  static const gradPurpleEnd = Color(0xFFD8B4FE);
  static const gradBlueStart = neonBlue;
  static const gradBlueEnd = neonCyan;
  static const gradSuccessStart = green;

  static const dividerColor = Color(0xFF1F2937);
  static const scBgColor = Color(0xFF0D1823);
}

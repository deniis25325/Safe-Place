import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Brand palette extracted from the app icon.
  static const Color primaryColor = Color(0xFF1F56E9);
  static const Color secondaryColor = Color(0xFF38BCF8);
  static const Color backgroundColor = Color(0xFFF4F8FC);
  static const Color accentColor = Color(0xFF103090);

  // Core aliases used across the existing codebase.
  static const Color primary = primaryColor;
  static const Color secondary = secondaryColor;
  static const Color background = backgroundColor;
  static const Color accent = accentColor;
  static const Color primaryDark = accentColor;

  // Neutrals and surfaces.
  static const Color white = Color(0xFFFFFFFF);
  static const Color clear = Color(0x00000000);
  static const Color surface = white;
  static const Color surfaceSoft = Color(0xFFF7FAFD);
  static const Color surfaceMuted = Color(0xFFF1F6FB);
  static const Color surfaceInteractive = Color(0xFFF4F8FC);

  // Typography and borders.
  static const Color textPrimary = Color(0xFF16325F);
  static const Color textSecondary = Color(0xFF5F7698);
  static const Color outline = Color(0xFFD8E3EF);

  // Semantic support colors.
  static const Color success = Color(0xFFB8DDBE);
  static const Color warning = Color(0xFFF1D69D);
  static const Color danger = Color(0xFFE8AAA6);

  // Screen and component gradients.
  static const Color authBackgroundTop = Color(0xFFF4F9FD);
  static const Color authBackgroundBottom = Color(0xFFFBFCFE);
  static const Color homeBackgroundTop = Color(0xFFF2F7FC);
  static const Color homeBackgroundBottom = Color(0xFFF8FBFE);
  static const Color mapGradientStart = Color(0xFFDCEAF7);
  static const Color mapGradientEnd = Color(0xFFF2F8FF);
}

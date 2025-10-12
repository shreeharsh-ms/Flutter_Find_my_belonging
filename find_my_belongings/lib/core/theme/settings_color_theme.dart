// lib/presentation/screens/settings/settings_color_theme.dart
import 'package:flutter/material.dart';

class SettingsColors {
  // Primary Colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryContainer = Color(0xFFE0E7FF);
  static const Color onPrimary = Colors.white;
  
  // Surface Colors
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFF8FAFC);
  static const Color onSurface = Color(0xFF1F2937);
  static const Color onSurfaceVariant = Color(0xFF6B7280);
  
  // Background Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color onBackground = Color(0xFF1F2937);
  
  // Error Colors
  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onError = Colors.white;
  
  // Success Colors
  static const Color success = Color(0xFF059669);
  static const Color successContainer = Color(0xFFD1FAE5);
  
  // Warning Colors
  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFEF3C7);
  
  // Neutral Colors
  static const Color outline = Color(0xFFE5E7EB);
  static const Color shadow = Color(0x1A000000);
  static const Color scrim = Color(0x52000000);
  
  // Section Colors
  static const Color sectionHeader = Color(0xFF374151);
  static const Color sectionBackground = Colors.white;
  static const Color tileBackground = Colors.white;
}

class SettingsTextStyles {
  // Headers
  static const TextStyle sectionHeader = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: SettingsColors.sectionHeader,
    letterSpacing: -0.25,
  );
  
  static const TextStyle subsectionHeader = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: SettingsColors.onSurface,
    letterSpacing: -0.2,
  );
  
  // Body Text
  static const TextStyle titleLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: SettingsColors.onSurface,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: SettingsColors.onSurface,
  );
  
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: SettingsColors.onSurfaceVariant,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: SettingsColors.onSurfaceVariant,
  );
  
  // Caption
  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: SettingsColors.onSurfaceVariant,
  );
  
  // Button Text
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: SettingsColors.onPrimary,
  );
  
  static const TextStyle destructiveButton = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: SettingsColors.error,
  );
}

class SettingsShadows {
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: SettingsColors.shadow,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> sectionShadow = [
    BoxShadow(
      color: SettingsColors.shadow,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

class SettingsBorderRadius {
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(12));
  static const BorderRadius sectionRadius = BorderRadius.all(Radius.circular(16));
  static const BorderRadius tileRadius = BorderRadius.all(Radius.circular(8));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(8));
}
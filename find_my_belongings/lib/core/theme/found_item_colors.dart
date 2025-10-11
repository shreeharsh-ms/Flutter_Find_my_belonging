// lib/core/theme/found_item_colors.dart
import 'package:flutter/material.dart';

class FoundItemColors {
  // ⚪ BACKGROUND & SURFACE
  static const Color background = Color(0xFFE8F5E9); // light green background
  static const Color surface = Color(0xFFFFFFFF);    // card surfaces
  static const Color surfaceVariant = Color(0xFFF1F8F1);
  static const Color outline = Color(0xFFB0CFA1);
  static const Color outlineVariant = Color(0xFFA5D6A7);

  // 🟣 APP BAR
  static const Color appBarBackground = Color(0xFFFFFFFF);
  static const Color appBarTitle = Color(0xFF2E7D32); // dark green
  static const Color appBarIcon = Color(0xFF4CAF50);  // medium green

  // ✍️ TEXT COLORS
  static const Color titleText = Color(0xFF2E7D32);      // dark green
  static const Color subtitleText = Color(0xFF558B2F);   // medium green
  static const Color bodyText = Color(0xFF33691E);

  // 🧩 SELECTION CARDS
  static const Color cardBackground = Color(0xFFFFFFFF); // all cards same color
  static const Color cardBorder = Color(0xFF81C784);     // light green border
  static const Color cardShadow = Color(0x14000000);

  static const Color selectedCardBorder = Color(0xFF388E3C); // darker green for border
  static const Color selectedCardShadow = Color(0x33000000);

  // 🟢 ICONS
  static const Color iconDefault = Color(0xFF4CAF50); // medium green
  static const Color iconSelected = Color(0xFF388E3C); // slightly darker green

  // 🔵 BUTTONS
  static const Color buttonBackground = Color(0xFF388E3C); // dark green
  static const Color buttonText = Color(0xFFFFFFFF);
  static const Color buttonDisabledBackground = Color(0xFFC8E6C9); // light green
  static const Color buttonDisabledText = Color(0xFF81C784);

  // 📊 PROGRESS INDICATOR
  static const Color progressBackground = Color(0xFFC8E6C9);
  static const Color progressFill = Color(0xFF388E3C);

  // ✅ STATUS COLORS
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE57373);
  static const Color warning = Color(0xFFFFB74D);

  // 🌫️ GLASS MORPHISM EFFECTS
  static const Color glassEffect1 = Color(0x1400FF00);
  static const Color glassEffect2 = Color(0x0A00FF00);
}

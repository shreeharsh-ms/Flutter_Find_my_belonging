// lib/presentation/screens/auth_colors.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AuthColors {
  // Background & Surface
  static const Color background = AppColors.background;
  static const Color surface = AppColors.surface;
  
  // Text Colors
  static const Color titleText = AppColors.onSurface;
  static const Color bodyText = AppColors.onSurfaceVariant;
  static const Color linkText = AppColors.primary;
  static const Color buttonText = AppColors.onPrimary;
  
  // Primary Colors
  static const Color primary = AppColors.primary;
  static const Color primaryContainer = AppColors.primaryContainer;
  
  // Button Colors
  static const Color filledButton = AppColors.primary;
  static const Color googleButton = AppColors.surface;
  static const Color appleButton = AppColors.black87;
  
  // Border & Divider
  static const Color border = AppColors.outlineVariant;
  static const Color socialButtonBorder = AppColors.outline;
  
  // Icon Colors
  static const Color icon = AppColors.onSurfaceVariant;
  static const Color socialIcon = AppColors.onSurface;
  
  // Success States
  static const Color successSnackBar = AppColors.success;
  
  // Text Field
  static const Color textFieldBackground = AppColors.surface;
  static const Color textFieldBorder = AppColors.outlineVariant;
  static const Color textFieldHint = AppColors.outlineVariant;
}

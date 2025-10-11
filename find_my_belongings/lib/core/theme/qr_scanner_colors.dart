// lib/presentation/screens/qr_scanner_colors.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class QRScannerColors {
  // Background & Surface
  static const Color background = AppColors.background;
  static const Color surface = AppColors.surfaceVariant;
  
  // App Bar
  static const Color appBarBackground = AppColors.surface;
  static const Color appBarTitle = AppColors.onSurface;
  
  // Scanner Frame
  static const Color scannerFrameBackground = AppColors.surface;
  static const Color scannerFrameBorder = AppColors.outlineVariant;
  static const Color scannerFrameShadow = AppColors.shadow;
  
  // Scanner Elements
  static const Color scannerCorners = AppColors.primary;
  static const Color scannerAnimation = AppColors.primary;
  static const Color scannerIcon = AppColors.onSurfaceVariant;
  static const Color scannerText = AppColors.onSurfaceVariant;
  
  // Buttons
  static const Color primaryButton = AppColors.primary;
  static const Color primaryButtonShadow = AppColors.shadowLight;
  static const Color primaryButtonText = AppColors.onPrimary;
  
  static const Color secondaryButton = AppColors.surface;
  static const Color secondaryButtonBorder = AppColors.outlineVariant;
  static const Color secondaryButtonText = AppColors.onSurface;
  
  // Text & Content
  static const Color titleText = AppColors.onSurface;
  static const Color bodyText = AppColors.onSurfaceVariant;
  static const Color infoText = AppColors.onSurfaceVariant;
  static const Color valueText = AppColors.onSurface;
  
  // Result Card
  static const Color resultCardBackground = AppColors.surface;
  static const Color resultCardShadow = AppColors.shadow;
  static const Color dragHandle = AppColors.outlineVariant;
  
  // Info Cards
  static const Color infoCardBackground = AppColors.surfaceVariant;
  static const Color infoCardBorder = AppColors.outlineVariant;
  
  // Status & Icons
  static const Color successSnackBar = AppColors.success;
  static const Color ownerIconBackground = AppColors.primary;
  static const Color ownerIcon = AppColors.onPrimary;
  
  // Footer
  static const Color footerText = AppColors.grey;
}

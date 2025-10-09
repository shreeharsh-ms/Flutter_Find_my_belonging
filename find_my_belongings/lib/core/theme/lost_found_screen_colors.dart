// lib/presentation/screens/lost_found_screen_colors.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LostFoundScreenColors {
  // App Bar
  static const Color appBarBackground = AppColors.surface;
  static const Color appBarForeground = AppColors.onSurface;
  static const Color appBarTitle = AppColors.onSurface;
  
  // Tab Bar
  static const Color tabIndicator = AppColors.primary;
  static const Color tabSelected = AppColors.primary;
  static const Color tabUnselected = AppColors.onSurfaceVariant;
  static const Color tabBorder = AppColors.outlineVariant;
  
  // Action Buttons
  static const Color reportLostButton = AppColors.primary;
  static const Color scanQRButton = AppColors.success;
  
  // Search & Filter
  static const Color filterHandle = AppColors.outline;
  
  // Bottom Sheet
  static const Color bottomSheetTitle = AppColors.onSurface;
  
  // Search Results
  static const Color lostStatusBackground = AppColors.errorContainer;
  static const Color lostStatusIcon = AppColors.error;
  static const Color lostStatusText = AppColors.error;
  static const Color foundStatusBackground = AppColors.successContainer;
  static const Color foundStatusIcon = AppColors.success;
  static const Color foundStatusText = AppColors.success;
  
  // Empty States & Icons
  static const Color emptyStateIcon = AppColors.outlineVariant;
  static const Color emptyStateText = AppColors.onSurfaceVariant;
  
  // SnackBar
  static const Color successSnackBar = AppColors.success;
}

// lib/presentation/widgets/auth_header.dart
import 'package:flutter/material.dart';
import '../../core/theme/auth_colors.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? icon;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo/Icon Section
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AuthColors.primary,
                AuthColors.primaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AuthColors.primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: icon ?? Icon(
              Icons.qr_code_scanner_rounded,
              size: 40,
              color: AuthColors.buttonText,
            ),
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Title
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AuthColors.titleText,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Subtitle
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AuthColors.bodyText,
            height: 1.4,
          ),
        ),
        
        const SizedBox(height: 40),
      ],
    );
  }
}
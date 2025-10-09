// lib/presentation/widgets/custom_button.dart
import 'package:flutter/material.dart';
import '../../core/theme/auth_colors.dart';

enum ButtonVariant { filled, outlined, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final bool loading;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.filled,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case ButtonVariant.filled:
        return FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: AuthColors.filledButton,
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AuthColors.buttonText,
                    ),
                  ),
                )
              : Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AuthColors.buttonText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
      
      case ButtonVariant.outlined:
        return OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: BorderSide(
              color: AuthColors.socialButtonBorder,
            ),
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AuthColors.primary,
                    ),
                  ),
                )
              : Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AuthColors.titleText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
      
      case ButtonVariant.text:
        return TextButton(
          onPressed: loading ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AuthColors.primary,
                    ),
                  ),
                )
              : Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AuthColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
    }
  }
}
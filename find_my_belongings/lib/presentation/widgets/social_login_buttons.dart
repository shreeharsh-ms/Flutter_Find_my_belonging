// lib/presentation/widgets/social_login_buttons.dart
import 'package:flutter/material.dart';
import '../../core/theme/auth_colors.dart';

class SocialLoginButtons extends StatelessWidget {
  final VoidCallback? onGoogleLogin;
  final VoidCallback? onAppleLogin;

  const SocialLoginButtons({
    super.key,
    this.onGoogleLogin,
    this.onAppleLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Divider with text
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Row(
            children: [
              Expanded(
                child: Divider(
                  color: AuthColors.socialButtonBorder,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Or continue with',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AuthColors.bodyText,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: AuthColors.socialButtonBorder,
                ),
              ),
            ],
          ),
        ),

        // Social buttons
        Row(
          children: [
            Expanded(
              child: _SocialButton(
                icon: Icons.g_mobiledata_rounded,
                text: 'Google',
                onPressed: onGoogleLogin,
                buttonColor: AuthColors.googleButton,
                iconColor: AuthColors.socialIcon,
                textColor: AuthColors.titleText,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SocialButton(
                icon: Icons.apple,
                text: 'Apple',
                onPressed: onAppleLogin,
                buttonColor: AuthColors.appleButton,
                iconColor: AuthColors.buttonText,
                textColor: AuthColors.buttonText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onPressed;
  final Color buttonColor;
  final Color iconColor;
  final Color textColor;

  const _SocialButton({
    required this.icon,
    required this.text,
    this.onPressed,
    required this.buttonColor,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        side: BorderSide(
          color: AuthColors.socialButtonBorder,
        ),
        backgroundColor: buttonColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: iconColor,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
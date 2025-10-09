// lib/presentation/widgets/empty_state_widget.dart
import 'package:flutter/material.dart';
import '../../core/theme/lost_found_screen_colors.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String actionText;
  final VoidCallback onAction;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionText,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: LostFoundScreenColors.emptyStateIcon,
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: LostFoundScreenColors.appBarTitle,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: LostFoundScreenColors.emptyStateText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(
                actionText.contains('Scan') ? Icons.qr_code_scanner_rounded : Icons.add_rounded,
              ),
              label: Text(actionText),
              style: FilledButton.styleFrom(
                backgroundColor: actionText.contains('Scan') 
                    ? LostFoundScreenColors.scanQRButton
                    : LostFoundScreenColors.reportLostButton,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// lib/presentation/widgets/notifications_section.dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NotificationsSection extends StatelessWidget {
  final List<Map<String, dynamic>> notifications;
  final Function(String) onNotificationTap;

  const NotificationsSection({
    super.key,
    required this.notifications,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              Badge(
                label: Text(
                  notifications.where((n) => !n['read']).length.toString(),
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Notifications List
          if (notifications.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_off_rounded,
                    size: 40,
                    color: AppColors.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No recent activity',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: notifications.map((notification) => 
                _buildNotificationCard(notification)
              ).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onNotificationTap(notification['id']),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: !notification['read'] 
                ? AppColors.primary.withOpacity(0.05)
                : AppColors.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !notification['read']
                  ? AppColors.primary.withOpacity(0.2)
                  : AppColors.outline.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              // Notification Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _getNotificationColor(notification['type']).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getNotificationIcon(notification['type']),
                  color: _getNotificationColor(notification['type']),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['message'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: !notification['read'] ? FontWeight.w600 : FontWeight.normal,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          notification['time'],
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        if (!notification['read']) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'New',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Forward Icon
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'scan':
        return AppColors.primary;
      case 'message':
        return AppColors.secondary;
      case 'found':
        return AppColors.success;
      default:
        return AppColors.onSurfaceVariant;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'scan':
        return Icons.qr_code_scanner_rounded;
      case 'message':
        return Icons.chat_bubble_outline_rounded;
      case 'found':
        return Icons.celebration_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }
}
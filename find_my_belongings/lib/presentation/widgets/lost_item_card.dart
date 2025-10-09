// lib/presentation/widgets/lost_item_card.dart
import 'package:flutter/material.dart';
import '../../core/theme/lost_found_screen_colors.dart';

class LostItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  final VoidCallback onContact;
  final VoidCallback onMarkFound;
  final bool showContactButton;

  const LostItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onContact,
    required this.onMarkFound,
    required this.showContactButton,
  });

  @override
  Widget build(BuildContext context) {
    final isLost = item['status'] == 'lost';
    final isOwnItem = item['ownerName'] == 'You';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Status Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isLost 
                          ? LostFoundScreenColors.lostStatusBackground
                          : LostFoundScreenColors.foundStatusBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isLost ? Icons.search_off_rounded : Icons.search_rounded,
                      color: isLost 
                          ? LostFoundScreenColors.lostStatusIcon 
                          : LostFoundScreenColors.foundStatusIcon,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Item Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['name'],
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['category'] ?? 'General',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isLost 
                          ? LostFoundScreenColors.lostStatusBackground 
                          : LostFoundScreenColors.foundStatusBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isLost ? 'Lost' : 'Found',
                      style: TextStyle(
                        color: isLost 
                            ? LostFoundScreenColors.lostStatusText 
                            : LostFoundScreenColors.foundStatusText,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                item['description'],
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              // Details Row
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item['location'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(item['date']),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Action Buttons
              Row(
                children: [
                  if (showContactButton && !isOwnItem) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onContact,
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: const Text('Contact'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onMarkFound,
                      icon: Icon(
                        isOwnItem ? Icons.check_rounded : Icons.flag_rounded,
                        size: 16,
                      ),
                      label: Text(isOwnItem ? 'Mark Found' : 'Claim Item'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        backgroundColor: isOwnItem 
                            ? LostFoundScreenColors.foundStatusIcon
                            : LostFoundScreenColors.reportLostButton,
                      ),
                    ),
                  ),
                ],
              ),
              // Reward (if available)
              if (item['reward'] != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.card_giftcard_rounded,
                        size: 14,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Reward: ${item['reward']}',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}
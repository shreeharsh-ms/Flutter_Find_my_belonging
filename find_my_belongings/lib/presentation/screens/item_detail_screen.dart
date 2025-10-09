// lib/presentation/screens/item_detail_screen.dart
import 'package:flutter/material.dart';

class ItemDetailScreen extends StatelessWidget {
  final Map<String, dynamic> item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final isLost = item['status'] == 'lost';
    
    return Scaffold(
      appBar: AppBar(
        title: Text(item['name']),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              // Share item details
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Image
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: item['image'] != null
                  ? Image.asset(item['image']!, fit: BoxFit.cover)
                  : Icon(
                      Icons.photo_rounded,
                      size: 64,
                      color: Colors.grey[400],
                    ),
            ),
            const SizedBox(height: 20),
            // Item Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isLost ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isLost ? 'LOST' : 'FOUND',
                style: TextStyle(
                  color: isLost ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Item Details
            Text(
              item['name'],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item['description'],
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            // Details Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3,
              children: [
                _DetailItem(
                  icon: Icons.location_on_rounded,
                  title: 'Location',
                  value: item['location'],
                ),
                _DetailItem(
                  icon: Icons.access_time_rounded,
                  title: 'Date & Time',
                  value: item['date'],
                ),
                _DetailItem(
                  icon: Icons.category_rounded,
                  title: 'Category',
                  value: item['category'] ?? 'General',
                ),
                if (item['reward'] != null)
                  _DetailItem(
                    icon: Icons.card_giftcard_rounded,
                    title: 'Reward',
                    value: item['reward'],
                  ),
              ],
            ),
            const SizedBox(height: 30),
            // Action Buttons
            if (!isLost || item['ownerName'] != 'You')
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    // Navigate to chat
                  },
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Contact Owner'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
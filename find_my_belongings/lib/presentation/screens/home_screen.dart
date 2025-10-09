import 'package:flutter/material.dart';
import '../../core/logger.dart';
import '../routes/app_routes.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Mock data for belongings
  final List<Map<String, String>> belongings = const [
    {'name': 'Wallet', 'location': 'Living Room'},
    {'name': 'Keys', 'location': 'Office Desk'},
    {'name': 'Backpack', 'location': 'Car'},
    {'name': 'Sunglasses', 'location': 'Kitchen'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find My Belongings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              AppLogger.i('Settings button clicked', tag: 'HomeScreen');
              Navigator.pushNamed(context, AppRoutes.settings);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search bar
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search for an item...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                AppLogger.d('Search input: $value', tag: 'HomeScreen');
                // TODO: implement search logic
              },
            ),
            const SizedBox(height: 20),

            // Grid/List of belongings
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 items per row
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: belongings.length,
                itemBuilder: (context, index) {
                  final item = belongings[index];
                  return CustomCard(
                    title: item['name']!,
                    subtitle: item['location']!,
                    onTap: () {
                      AppLogger.i(
                        'Clicked on ${item['name']}',
                        tag: 'HomeScreen',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Selected ${item['name']}')),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

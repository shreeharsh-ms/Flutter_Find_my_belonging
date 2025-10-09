// lib/presentation/widgets/search_filter_bar.dart
import 'package:flutter/material.dart';
import '../../core/theme/lost_found_screen_colors.dart';

class SearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;

  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: LostFoundScreenColors.appBarBackground,
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: LostFoundScreenColors.tabBorder,
                ),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: LostFoundScreenColors.tabUnselected,
                  ),
                  hintText: 'Search items...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Filter Button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: LostFoundScreenColors.tabBorder,
              ),
            ),
            child: IconButton(
              onPressed: onFilterTap,
              icon: Icon(
                Icons.filter_list_rounded,
                color: LostFoundScreenColors.tabUnselected,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
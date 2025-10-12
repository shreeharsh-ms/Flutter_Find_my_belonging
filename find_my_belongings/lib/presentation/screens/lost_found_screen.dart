// lib/presentation/screens/lost_found_screen.dart
import 'package:flutter/material.dart';
import '../../core/logger.dart';
import '../../core/theme/app_colors.dart';
import '../widgets/lost_item_card.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/custom_bottom_nav.dart';
import 'qr_scanner_screen.dart';
import 'report_lost_item_screen.dart';
import 'item_detail_screen.dart';
import 'chat_screen.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/services.dart';   // for SystemUiOverlayStyle
import '../../core/theme/lost_found_screen_colors.dart'; // Import the color file

class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({super.key});

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  int _currentIndex = 1; // Lost & Found is active
  
  // Mock data - replace with real data from backend
  final List<Map<String, dynamic>> _lostItems = [
    {
      'id': '1',
      'name': 'Black Backpack',
      'description': 'Contains laptop and books',
      'location': 'Library - 2nd Floor',
      'date': '2025-10-06 14:30',
      'status': 'lost',
      'image': null,
      'ownerName': 'You',
      'ownerContact': 'shivam@college.edu',
      'category': 'Bag',
      'reward': '₹500',
    },
    {
      'id': '2',
      'name': 'Brown Wallet',
      'description': 'Leather wallet with ID cards',
      'location': 'Cafeteria',
      'date': '2025-10-05 09:15',
      'status': 'lost',
      'image': null,
      'ownerName': 'You',
      'ownerContact': 'shivam@college.edu',
      'category': 'Wallet',
      'reward': '₹200',
    },
  ];

  final List<Map<String, dynamic>> _foundItems = [
    {
      'id': '3',
      'name': 'Water Bottle',
      'description': 'Blue metal water bottle',
      'location': 'Sports Complex',
      'date': '2025-10-06 16:45',
      'status': 'found',
      'image': null,
      'finderName': 'Rahul Sharma',
      'finderContact': 'rahul@college.edu',
      'category': 'Accessories',
      'claimed': false,
    },
    {
      'id': '4',
      'name': 'Textbook - Physics',
      'description': 'Class 12 Physics textbook',
      'location': 'Lecture Hall A',
      'date': '2025-10-06 11:20',
      'status': 'found',
      'image': null,
      'finderName': 'Priya Patel',
      'finderContact': 'priya@college.edu',
      'category': 'Books',
      'claimed': false,
    },
  ];

  List<Map<String, dynamic>> get _filteredLostItems {
    final searchText = _searchController.text.toLowerCase();
    if (searchText.isEmpty) return _lostItems;
    return _lostItems.where((item) {
      return item['name'].toLowerCase().contains(searchText) ||
             item['location'].toLowerCase().contains(searchText) ||
             item['description'].toLowerCase().contains(searchText);
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredFoundItems {
    final searchText = _searchController.text.toLowerCase();
    if (searchText.isEmpty) return _foundItems;
    return _foundItems.where((item) {
      return item['name'].toLowerCase().contains(searchText) ||
             item['location'].toLowerCase().contains(searchText) ||
             item['description'].toLowerCase().contains(searchText);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleReportLost() {
    AppLogger.i('Report lost item tapped', tag: 'LostFoundScreen');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportLostItemScreen()),
    );
  }

  void _handleScanQR() {
    AppLogger.i('Scan QR tapped', tag: 'LostFoundScreen');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QRScannerScreen()),
    );
  }

  void _handleItemTap(Map<String, dynamic> item) {
    AppLogger.i('Item tapped: ${item['id']}', tag: 'LostFoundScreen');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
    );
  }

  void _handleContactOwner(Map<String, dynamic> item) {
    AppLogger.i('Contact owner: ${item['id']}', tag: 'LostFoundScreen');
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ChatScreen(
      item: item,
      scannedOwner: {
        'ownerName': item['finderName'] ?? 'Finder',
        'ownerEmail': item['finderContact'] ?? '',
        'userId': item['finderId'] ?? '', // optional if you have an ID
      },
      loggedUser: {
        'name': 'Me',          // replace with actual logged-in user info
        'email': 'me@email.com',
        'id': 'myId',
      },
    ),
  ),
);
;
  }

  void _handleMarkAsFound(String itemId) {
    AppLogger.i('Mark as found: $itemId', tag: 'LostFoundScreen');
    setState(() {
      final item = _lostItems.firstWhere((item) => item['id'] == itemId);
      _lostItems.remove(item);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item marked as found!'),
        backgroundColor: LostFoundScreenColors.successSnackBar,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleClaimItem(String itemId) {
    AppLogger.i('Claim item: $itemId', tag: 'LostFoundScreen');
    setState(() {
      final item = _foundItems.firstWhere((item) => item['id'] == itemId);
      item['claimed'] = true;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item claimed! Contacting finder...'),
        backgroundColor: LostFoundScreenColors.successSnackBar,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  int _currentNavIndex = 1; // <-- Assuming Lost & Found is index 1

  void _onNavItemTapped(int index) {
    if (index == _currentNavIndex) return; // Already on current screen
    
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
        break;
      case 1:
        // Already here - do nothing
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(context, '/messages', (route) => false);
        break;
      case 3:
        Navigator.pushNamedAndRemoveUntil(context, '/settings', (route) => false);
        break;
    }

    setState(() {
      _currentNavIndex = index; // <-- Update it AFTER navigation
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Lost & Found',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: LostFoundScreenColors.appBarTitle,
          ),
        ),
        backgroundColor: LostFoundScreenColors.appBarBackground,
        foregroundColor: LostFoundScreenColors.appBarForeground,
        elevation: 0.5,
        systemOverlayStyle: kIsWeb ? null : SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            onPressed: () {
              showSearch(
                context: context,
                delegate: LostFoundSearchDelegate(
                  lostItems: _lostItems,
                  foundItems: _foundItems,
                  onItemTap: _handleItemTap,
                ),
              );
            },
            icon: const Icon(Icons.search_rounded, size: 22),
            tooltip: 'Search',
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: LostFoundScreenColors.tabBorder),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              indicatorColor: LostFoundScreenColors.tabIndicator,
              labelColor: LostFoundScreenColors.tabSelected,
              unselectedLabelColor: LostFoundScreenColors.tabUnselected,
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded, size: 18),
                      SizedBox(width: 6),
                      Text('Lost'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_rounded, size: 18),
                      SizedBox(width: 6),
                      Text('Found'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          SearchFilterBar(
            controller: _searchController,
            onChanged: (value) => setState(() {}),
            onFilterTap: () {
              AppLogger.i('Filter tapped', tag: 'LostFoundScreen');
              _showFilterBottomSheet();
            },
          ),
          
          // Action Buttons Row (replacing FABs)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.add_rounded,
                    label: 'Report Lost',
                    onPressed: _handleReportLost,
                    color: LostFoundScreenColors.reportLostButton,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.qr_code_scanner_rounded,
                    label: 'Scan QR',
                    onPressed: _handleScanQR,
                    color: LostFoundScreenColors.scanQRButton,
                  ),
                ),
              ],
            ),
          ),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLostItemsTab(),
                _buildFoundItemsTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.onPrimary, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLostItemsTab() {
    if (_filteredLostItems.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'No Lost Items',
        subtitle: _searchController.text.isEmpty
            ? 'You haven\'t reported any lost items yet'
            : 'No items found for "${_searchController.text}"',
        actionText: 'Report Lost Item',
        onAction: _handleReportLost,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _filteredLostItems.length,
        itemBuilder: (context, index) {
          final item = _filteredLostItems[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: LostItemCard(
              item: item,
              onTap: () => _handleItemTap(item),
              onContact: () => _handleContactOwner(item),
              onMarkFound: () => _handleMarkAsFound(item['id']),
              showContactButton: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoundItemsTab() {
    if (_filteredFoundItems.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_rounded,
        title: 'No Found Items',
        subtitle: _searchController.text.isEmpty
            ? 'No items have been reported found yet'
            : 'No items found for "${_searchController.text}"',
        actionText: 'Scan QR Code',
        onAction: _handleScanQR,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _filteredFoundItems.length,
        itemBuilder: (context, index) {
          final item = _filteredFoundItems[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: LostItemCard(
              item: item,
              onTap: () => _handleItemTap(item),
              onContact: () => _handleContactOwner(item),
              onMarkFound: () => _handleClaimItem(item['id']),
              showContactButton: true,
            ),
          );
        },
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: LostFoundScreenColors.filterHandle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Filters',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: LostFoundScreenColors.bottomSheetTitle,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Category',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: LostFoundScreenColors.bottomSheetTitle,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Electronics', 'Books', 'Bags', 'Accessories', 'Others']
                    .map((category) => FilterChip(
                          label: Text(
                            category,
                            style: const TextStyle(fontSize: 13),
                          ),
                          selected: category == 'All',
                          onSelected: (selected) {},
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Date Range',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: LostFoundScreenColors.bottomSheetTitle,
                ),
              ),
              const SizedBox(height: 10),
              // Add date range picker here
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: LostFoundScreenColors.reportLostButton,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LostFoundSearchDelegate extends SearchDelegate {
  final List<Map<String, dynamic>> lostItems;
  final List<Map<String, dynamic>> foundItems;
  final Function(Map<String, dynamic>) onItemTap;

  LostFoundSearchDelegate({
    required this.lostItems,
    required this.foundItems,
    required this.onItemTap,
  });

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear_rounded, size: 22),
        onPressed: () {
          if (query.isEmpty) {
            close(context, null);
          } else {
            query = '';
          }
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded, size: 22),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final allItems = [...lostItems, ...foundItems];
    final results = allItems.where((item) {
      final name = (item['name'] ?? '').toString().toLowerCase();
      final location = (item['location'] ?? '').toString().toLowerCase();
      final description = (item['description'] ?? '').toString().toLowerCase();
      final q = query.toLowerCase();
      return name.contains(q) || location.contains(q) || description.contains(q);
    }).toList();

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: LostFoundScreenColors.emptyStateIcon,
            ),
            const SizedBox(height: 16),
            Text(
              'No items found for "$query"',
              style: TextStyle(
                fontSize: 16,
                color: LostFoundScreenColors.emptyStateText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        final isLost = item['status'] == 'lost';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Container(
                width: 36,
                height: 36,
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
                  size: 18,
                ),
              ),
              title: Text(
                item['name'] ?? 'Unknown',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              subtitle: Text(
                item['location'] ?? 'Unknown location',
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isLost 
                      ? LostFoundScreenColors.lostStatusBackground 
                      : LostFoundScreenColors.foundStatusBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isLost ? 'Lost' : 'Found',
                  style: TextStyle(
                    fontSize: 12,
                    color: isLost 
                        ? LostFoundScreenColors.lostStatusText 
                        : LostFoundScreenColors.foundStatusText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              onTap: () {
                onItemTap(item);
                close(context, null);
              },
            ),
          ),
        );
      },
    );
  }
}
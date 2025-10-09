// lib/presentation/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../../core/logger.dart';
import '../../core/theme/dashboard_color.dart'; // Import the color constants
import '../widgets/profile_summary_card.dart';
import '../widgets/lost_items_panel.dart';
import '../widgets/notifications_section.dart';
import '../widgets/custom_bottom_nav.dart';
import '../routes/app_routes.dart';
import 'report_lost_item_screen.dart';
import 'qr_scanner_screen.dart';
import 'lost_found_screen.dart';
import 'messages_screen.dart';
import 'settings_screen.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/services.dart';   // for SystemUiOverlayStyle
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/grabDashBoard.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _loading = true;
Map<String, dynamic>? _dashboardData;
String? _errorMessage;

@override
void initState() {
  super.initState();
  _loadDashboard();
}

Future<void> _loadDashboard() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      setState(() {
        _errorMessage = 'No token found. Please log in again.';
        _loading = false;
      });
      Navigator.pushReplacementNamed(context, AppRoutes.login);
      return;
    }

    final result = await ApiService.fetchDashboard(token);
    if (result.containsKey('error')) {
      setState(() {
        _errorMessage = result['error'];
        _loading = false;
      });
      return;
    }
    if (result['error'] == 'Invalid token') {
  await prefs.remove('token');
  Navigator.pushReplacementNamed(context, AppRoutes.login);
}


    setState(() {
      _dashboardData = result;
      _loading = false;
    });

  } catch (e) {
    setState(() {
      _errorMessage = 'Failed to load dashboard: $e';
      _loading = false;
    });
  }
}


  // Mock data - replace with real data from your backend
  final Map<String, dynamic> _userData = {
    'name': 'Shivam',
    'id': 'CSE2025-123',
    'email': 'shivam@college.edu',
    'profileImage': null,
  };

  final List<Map<String, dynamic>> _lostItems = [
    {
      'id': '1',
      'title': 'Bag near Library',
      'description': 'Black backpack with laptop and books',
      'time': '2 hrs ago',
      'status': 'active',
      'location': 'Library Building',
    },
    {
      'id': '2',
      'title': 'Wallet',
      'description': 'Brown leather wallet with ID cards',
      'time': 'Yesterday',
      'status': 'pending',
      'location': 'Cafeteria',
    },
  ];

  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'type': 'scan',
      'message': 'Someone scanned your QR near Campus Cafeteria',
      'time': '5 min ago',
      'read': false,
    },
    {
      'id': '2',
      'type': 'message',
      'message': 'Someone messaged you about your lost bag',
      'time': '1 hr ago',
      'read': true,
    },
  ];


  void _onItemTapped(int index) {
    setState(() => _currentIndex = index);
    
    // Handle navigation to different screens
    switch (index) {
      case 0: // Home (current)
        break;
      case 1: // Lost & Found
        Navigator.pushReplacementNamed(context, AppRoutes.lostFound);
        break;
      case 2: // Messages
        Navigator.pushReplacementNamed(context, AppRoutes.messages);
        break;
      case 3: // Settings
        Navigator.pushReplacementNamed(context, AppRoutes.settings);
        break;
    }
  }

  void _navigateToLostFound() {
    AppLogger.i('Navigating to Lost & Found', tag: 'Dashboard');
    Navigator.pushNamed(context, AppRoutes.lostFound);
  }

  void _navigateToMessages() {
    AppLogger.i('Navigating to Messages', tag: 'Dashboard');
    Navigator.pushNamed(context, AppRoutes.messages);
  }

  void _navigateToSettings() {
    AppLogger.i('Navigating to Settings', tag: 'Dashboard');
    Navigator.pushNamed(context, AppRoutes.settings);
  }

  void _handleReportLostItem() {
    AppLogger.i('Report lost item tapped', tag: 'Dashboard');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportLostItemScreen()),
    );
  }

  void _handleScanQR() {
    AppLogger.i('Scan QR tapped', tag: 'Dashboard');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QRScannerScreen()),
    );
  }

  void _handleMarkAsFound(String itemId) {
    AppLogger.i('Mark as found: $itemId', tag: 'Dashboard');
    setState(() {
      _lostItems.removeWhere((item) => item['id'] == itemId);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item marked as found!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _handleNotificationTap(String notificationId) {
    AppLogger.i('Notification tapped: $notificationId', tag: 'Dashboard');
    // Navigate to chat or details screen
    _navigateToMessages();
  }

  void _handleEditProfile() {
    AppLogger.i('Edit profile tapped', tag: 'Dashboard');
    // Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen()));
  }

  void _handleDownloadQR() {
    AppLogger.i('Download QR tapped', tag: 'Dashboard');
    // Implement QR download functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('QR Code downloaded successfully!'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
  return const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );
}

if (_errorMessage != null) {
  return Scaffold(
    body: Center(
      child: Text(
        _errorMessage!,
        style: TextStyle(color: Colors.red, fontSize: 16),
      ),
    ),
  );
}
final user = _dashboardData?['user'] ?? {};
final userName = user['full_name'] ?? 'User';
final userId = user['student_id'] ?? 'Unknown';
final userEmail = user['email'] ?? 'N/A';


    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
        'Welcome, $userName 👋',

          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onSurface,
        elevation: 0.5,
        systemOverlayStyle: kIsWeb ? null : SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            onPressed: () {
              AppLogger.i('Notifications icon tapped', tag: 'Dashboard');
              _navigateToMessages();
            },
            icon: Badge(
              isLabelVisible: _notifications.any((n) => !n['read']),
              label: Text(
                _notifications.where((n) => !n['read']).length.toString(),
                style: const TextStyle(fontSize: 10),
              ),
              child: const Icon(Icons.notifications_outlined, size: 22),
            ),
          ),
          IconButton(
            onPressed: _navigateToSettings,
            icon: const Icon(Icons.settings_outlined, size: 22),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Summary Card
ProfileSummaryCard(
  userName: userName,
  userId: userId,
  userEmail: userEmail,
  profileImage: user['profile_image'],
  onEditProfile: _handleEditProfile,
  onDownloadQR: _handleDownloadQR,
),



            const SizedBox(height: 20),

            // Quick Actions Row
            _buildQuickActions(),

            const SizedBox(height: 20),

            // Lost Items Panel
            LostItemsPanel(
              lostItems: _lostItems,
              onReportLost: _handleReportLostItem,
              onMarkAsFound: _handleMarkAsFound,
            ),

            const SizedBox(height: 20),

            // Notifications Section
            NotificationsSection(
              notifications: _notifications,
              onNotificationTap: _handleNotificationTap,
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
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
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.add_rounded,
                  label: 'Report Lost',
                  onPressed: _handleReportLostItem,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR',
                  onPressed: _handleScanQR,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.search_rounded,
                  label: 'Browse',
                  onPressed: _navigateToLostFound,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.onPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
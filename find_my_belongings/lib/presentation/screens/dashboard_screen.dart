import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/logger.dart';
import '../../core/utils/qr_download_service.dart';
import '../../core/theme/dashboard_color.dart';
import '../widgets/profile_summary_card.dart';
import '../widgets/lost_items_panel.dart';
import 'lost_item_details_screen.dart'; 
import '../widgets/notifications_section.dart';
import '../widgets/custom_bottom_nav.dart';
import '../routes/app_routes.dart';
import 'report_lost_item_screen.dart';
import 'qr_scanner_screen.dart';
import 'lost_found_screen.dart';
import 'messages_screen.dart';
import 'settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/services/grabDashBoard.dart';
import '../../data/services/found_items_service.dart';
import 'found_item_detail_screen.dart';
import 'dart:convert';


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
  List<dynamic> _foundItemsReports = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _loadFoundItemsReports();
  }

  Future<void> _loadFoundItemsReports() async {
    try {
      final result = await FoundItemsService.getFoundItemsReportedToMe();
      if (result['success'] == true) {
        setState(() {
          _foundItemsReports = result['reports'] ?? [];
        });
      }
    } catch (e) {
      print('Error loading found items: $e');
    }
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

  // Mock data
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
    
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.lostFound);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.messages);
        break;
      case 3:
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

  void _handleFoundItemTap(Map<String, dynamic> report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoundItemDetailScreen(
          report: report,
          onStatusUpdate: _loadFoundItemsReports,
        ),
      ),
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
    _navigateToMessages();
  }

  void _handleEditProfile() {
    AppLogger.i('Edit profile tapped', tag: 'Dashboard');
  }

// In your dashboard_screen.dart, update the _handleDownloadQR method:

// In your ProfileSummaryCard, update the download functionality:

void _handleDownloadQR() async {
  AppLogger.i('Download QR tapped', tag: 'Dashboard');
  
  try {
    final prefs = await SharedPreferences.getInstance();
    final customId = prefs.getString('custom_id') ?? 'FMB_USER_UNKNOWN';
    final qrBase64 = prefs.getString('user_qr');
    final userName = prefs.getString('userName') ?? 'User';
    final userEmail = prefs.getString('userEmail') ?? 'N/A';
    
    Uint8List? qrBytes;
    if (qrBase64 != null) {
      qrBytes = base64Decode(qrBase64);
    }

    await QRDownloadService.downloadQRCode(
      qrData: customId,
      fileName: 'MyQRCode_${customId.split('_').last}',
      userName: userName,
      userEmail: userEmail,
      qrImageBytes: qrBytes,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Professional QR Code downloaded successfully!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to download QR code: ${e.toString()}'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
  Widget _buildRecentActivity() {
    return Container(
      width: double.infinity, // Make it full width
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
              if (_foundItemsReports.isNotEmpty)
                Badge(
                  label: Text(_foundItemsReports.length.toString()),
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.onPrimary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          if (_foundItemsReports.isEmpty) 
            _buildEmptyState()
          else 
            _buildActivityList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity, // Full width
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 64,
            color: AppColors.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Recent Activity',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'When someone finds your lost items, they will appear here',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList() {
    return Column(
      children: [
        Column(
          children: _foundItemsReports.take(3).map((report) {
            return _buildFoundItemCard(report);
          }).toList(),
        ),
        if (_foundItemsReports.length > 3) ...[
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _navigateToLostFound,
              child: Text(
                'View All (${_foundItemsReports.length})',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFoundItemCard(Map<String, dynamic> report) {
    final itemName = report['item_name'] ?? 'Unknown Item';
    final finderName = report['finder_name'] ?? 'Someone';
    final foundLocation = report['found_location'] ?? 'Unknown Location';
    final status = report['status'] ?? 'reported';
    final foundDate = report['found_date_time'] != null 
        ? _formatDateTime(report['found_date_time'])
        : 'Recently';

    Color statusColor = AppColors.primary;
    String statusText = 'Reported';
    
    switch (status) {
      case 'contacted':
        statusColor = AppColors.secondary;
        statusText = 'Contacted';
        break;
      case 'returned':
        statusColor = AppColors.success;
        statusText = 'Returned';
        break;
      case 'closed':
        statusColor = AppColors.onSurface.withOpacity(0.5);
        statusText = 'Closed';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: () => _handleFoundItemTap(report),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity, // Full width
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.surfaceVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.find_in_page_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        itemName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Found by $finderName • $foundLocation',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        foundDate,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
      if (difference.inHours < 24) return '${difference.inHours}h ago';
      if (difference.inDays < 7) return '${difference.inDays}d ago';
      
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return 'Recently';
    }
  }

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity, // Full width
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
        color: Colors.transparent,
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
                  color: Colors.white,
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
            style: const TextStyle(color: Colors.red, fontSize: 16),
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
            onPressed: _navigateToMessages,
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
            ProfileSummaryCard(
              userName: userName,
              userId: userId,
              userEmail: userEmail,
              profileImage: user['profile_image'],
              onEditProfile: _handleEditProfile,
              onDownloadQR: _handleDownloadQR,
            ),

            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
            _buildRecentActivity(), // This is our main recent activity section
            const SizedBox(height: 20),
LostItemsPanel(
  onReportLost: _handleReportLostItem,
  onItemTap: (reportId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LostItemDetailsScreen(reportId: reportId),
      ),
    );
  },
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
}
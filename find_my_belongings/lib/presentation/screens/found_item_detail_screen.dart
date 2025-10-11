// lib/presentation/screens/found_item_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/findItemreport.dart';
import '../../data/services/found_items_service.dart';
import '../routes/app_routes.dart';

class FoundItemDetailScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  final VoidCallback onStatusUpdate;

  const FoundItemDetailScreen({
    super.key,
    required this.report,
    required this.onStatusUpdate,
  });

  @override
  State<FoundItemDetailScreen> createState() => _FoundItemDetailScreenState();
}

class _FoundItemDetailScreenState extends State<FoundItemDetailScreen> {
  bool _updatingStatus = false;

  String _getStatusText(String status) {
    switch (status) {
      case 'reported':
        return 'Reported';
      case 'contacted':
        return 'Contacted';
      case 'returned':
        return 'Returned';
      case 'closed':
        return 'Closed';
      default:
        return 'Reported';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'reported':
        return AppTheme.primaryColor;
      case 'contacted':
        return Colors.orange;
      case 'returned':
        return AppTheme.successColor;
      case 'closed':
        return Colors.grey;
      default:
        return AppTheme.primaryColor;
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() {
      _updatingStatus = true;
    });

    try {
      final result = await FoundItemsService.updateFoundItemStatus(
        reportId: widget.report['report_id'],
        status: newStatus,
      );

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to ${_getStatusText(newStatus)}'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        widget.onStatusUpdate();
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to update status'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingStatus = false;
        });
      }
    }
  }

  void _initiateChat() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedUser = {
      'userId': prefs.getString('userId'),
      'name': prefs.getString('userName'),
      'email': prefs.getString('userEmail'),
    };

    Navigator.pushNamed(
      context,
      AppRoutes.chat,
      arguments: {
        'item': {
          'name': widget.report['item_name'],
          'category': widget.report['item_category'],
        },
        'scannedOwner': {
          'userId': widget.report['finder_id'],
          'name': widget.report['finder_name'],
          'email': widget.report['finder_email'],
        },
        'loggedUser': loggedUser,
      },
    );
  }

  void _showActionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
          ),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'What would you like to do?',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingL),
                
                // Chat Option
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _initiateChat();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_rounded, size: 20),
                        SizedBox(width: AppTheme.spacingS),
                        Text('Chat with Finder'),
                      ],
                    ),
                  ),
                ),

                // Thank You Option
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _updateStatus('closed');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Thank you message sent to ${widget.report['finder_name']}'),
                          backgroundColor: AppTheme.successColor,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.successColor,
                      side: BorderSide(color: AppTheme.successColor),
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.thumb_up_rounded, size: 20),
                        SizedBox(width: AppTheme.spacingS),
                        Text('Say Thank You & Close'),
                      ],
                    ),
                  ),
                ),

                // Cancel Option
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppTheme.textTertiary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final status = report['status'] ?? 'reported';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Found Item Details",
          style: AppTheme.titleLarge,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
      ),
      body: _updatingStatus
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Badge
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusM),
                      border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle_rounded,
                          color: _getStatusColor(status),
                          size: 12,
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        Text(
                          _getStatusText(status),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(status),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppTheme.spacingXL),

                  // Item Information
                  _buildInfoSection(
                    icon: Icons.category_rounded,
                    title: 'Item Information',
                    children: [
                      _buildInfoRow('Item Name', report['item_name']),
                      _buildInfoRow('Category', report['item_category']),
                      _buildInfoRow('Description', report['item_description']),
                      _buildInfoRow('Found Location', report['found_location']),
                      _buildInfoRow(
                        'Found Date', 
                        report['found_date_time'] != null 
                            ? _formatDateTime(report['found_date_time'])
                            : 'Unknown'
                      ),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spacingXL),

                  // Finder Information
                  _buildInfoSection(
                    icon: Icons.person_rounded,
                    title: 'Finder Information',
                    children: [
                      _buildInfoRow('Name', report['finder_name']),
                      _buildInfoRow('Department', report['finder_department']),
                      _buildInfoRow('Email', report['finder_email']),
                      if (report['finder_phone'] != null && report['finder_phone'].isNotEmpty)
                        _buildInfoRow('Phone', report['finder_phone']),
                    ],
                  ),

                  const SizedBox(height: AppTheme.spacingXL),

                  // Action Buttons
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTheme.spacingL),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
                      boxShadow: const [AppTheme.cardShadow],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Next Steps',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                        Text(
                          'You can chat with the finder for more details or thank them and close this report.',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTheme.spacingL),
                        
                        // Primary Action Button
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
                            boxShadow: const [AppTheme.buttonShadow],
                          ),
                          child: ElevatedButton(
                            onPressed: _showActionDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingL),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.help_rounded, size: 20),
                                SizedBox(width: AppTheme.spacingS),
                                Text(
                                  'Choose Action',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AppTheme.spacingM),

                        // Status Update Buttons
                        if (status != 'returned' && status != 'closed') ...[
                          const SizedBox(height: AppTheme.spacingM),
                          const Divider(),
                          const SizedBox(height: AppTheme.spacingM),
                          Text(
                            'Update Status',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Wrap(
                            spacing: AppTheme.spacingS,
                            runSpacing: AppTheme.spacingS,
                            children: [
                              if (status == 'reported')
                                _buildStatusChip('Contacted', Colors.orange, 'contacted'),
                              if (status == 'contacted')
                                _buildStatusChip('Returned', AppTheme.successColor, 'returned'),
                              _buildStatusChip('Close', Colors.grey, 'closed'),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: AppTheme.spacingXXL),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusL),
        boxShadow: const [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: AppTheme.primaryColor),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Text(
                title,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not specified',
              style: AppTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color, String status) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color.withOpacity(0.3)),
      onPressed: () => _updateStatus(status),
    );
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown date';
    }
  }
}
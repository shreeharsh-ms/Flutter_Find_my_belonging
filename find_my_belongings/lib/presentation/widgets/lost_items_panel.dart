import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/lost_items_api.dart';

class LostItemsPanel extends StatefulWidget {
  final VoidCallback onReportLost;
  final Function(String) onItemTap;

  const LostItemsPanel({
    super.key,
    required this.onReportLost,
    required this.onItemTap,
  });

  @override
  State<LostItemsPanel> createState() => _LostItemsPanelState();
}

class _LostItemsPanelState extends State<LostItemsPanel> {
  final LostItemsApi _lostItemsApi = LostItemsApi();
  List<dynamic> _lostItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLostItems();
  }

  Future<void> _loadLostItems() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      final items = await _lostItemsApi.getMyLostReports();
      setState(() {
        _lostItems = items;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading lost items: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsFound(String reportId) async {
    try {
      await _lostItemsApi.markAsFound(reportId);
      // Refresh the list
      await _loadLostItems();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item marked as found!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to mark as found: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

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
                'Your Lost Items',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              Badge(
                label: Text(
                  _lostItems.length.toString(),
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Report Lost Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
              ),
            ),
            child: InkWell(
              onTap: widget.onReportLost,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Report Lost Item',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // Loading State
          if (_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            )
          
          // Empty State
          else if (_lostItems.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: AppColors.onSurfaceVariant.withOpacity(0.5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No lost items reported',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          
          // Lost Items List
          else
            Column(
              children: _lostItems.map((item) => _buildLostItemCard(item)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildLostItemCard(Map<String, dynamic> item) {
    final status = item['status'] ?? 'reported';
    final isActive = status == 'reported' || status == 'investigating';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          // Status Icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getStatusColor(status).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(status),
              color: _getStatusColor(status),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          
          // Item Details
          Expanded(
            child: InkWell(
              onTap: () => widget.onItemTap(item['report_id']),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['item_name'] ?? 'Unknown Item',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['color_features'] ?? 'No description',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item['location'] ?? 'Unknown location',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(item['loss_date_time'] ?? item['created_at']),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Status: ${_formatStatus(status)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: _getStatusColor(status),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Found Button (only for active items)
          if (isActive)
            IconButton(
              onPressed: () => _markAsFound(item['report_id']),
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.success,
                size: 20,
              ),
              tooltip: 'Mark as Found',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Unknown time';
    }
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'reported':
        return 'Reported';
      case 'investigating':
        return 'Investigating';
      case 'found':
        return 'Found';
      case 'closed':
        return 'Closed';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'reported':
        return AppColors.error;
      case 'investigating':
        return AppColors.warning;
      case 'found':
      case 'closed':
        return AppColors.success;
      default:
        return AppColors.onSurfaceVariant;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'reported':
        return Icons.search_rounded;
      case 'investigating':
        return Icons.pending_actions_rounded;
      case 'found':
      case 'closed':
        return Icons.check_circle_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}
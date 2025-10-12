import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/logger.dart';
import '../../core/theme/app_colors.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../data/services/grabDashBoard.dart';
import '../../core/utils/qr_download_service.dart';
class QRGeneratorScreen extends StatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen> {
  Uint8List? _qrImageBytes;
  String? _userQrData;
  bool _isDownloading = false;

  Map<String, dynamic> _userData = {
    'name': 'User',
    'id': 'Unknown',
    'email': 'N/A',
    'phone': 'N/A',
    'department': 'N/A',
  };

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    await _loadUserInfoFromApi();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadUserQrData() async {
    final prefs = await SharedPreferences.getInstance();
    final customId = prefs.getString('custom_id');

    if (customId != null) {
      setState(() {
        _userQrData = customId;
      });

      await _loadQRFromPrefs();

      if (_qrImageBytes == null) {
        await _generateAndSaveQR();
      }
    } else {
      setState(() {
        _userQrData = "FMB_USER_UNKNOWN";
      });
    }
  }

  Future<void> _generateAndSaveQR() async {
    if (_userQrData == null) return;

    final qrPainter = QrPainter(
      data: _userQrData!,
      version: QrVersions.auto,
      gapless: false,
      color: Colors.black,
      emptyColor: Colors.white,
    );

    final picData = await qrPainter.toImageData(300); // Increased size for better quality
    final bytes = picData!.buffer.asUint8List();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_qr', base64Encode(bytes));

    setState(() {
      _qrImageBytes = bytes;
    });
  }

  Future<void> _loadQRFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final qrBase64 = prefs.getString('user_qr');
    if (qrBase64 != null) {
      setState(() {
        _qrImageBytes = base64Decode(qrBase64);
      });
    }
  }

  Future<void> _loadUserInfoFromApi() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        AppLogger.e('No token found', tag: 'QRGeneratorScreen');
        return;
      }

      final result = await ApiService.fetchDashboard(token);

      if (result.containsKey('error')) {
        AppLogger.e('Error fetching dashboard: ${result['error']}', tag: 'QRGeneratorScreen');
        return;
      }

      final user = result['user'] ?? {};

      // Save to SharedPreferences
      await prefs.setString('full_name', user['full_name'] ?? 'User');
      await prefs.setString('student_id', user['student_id'] ?? 'Unknown');
      await prefs.setString('email', user['email'] ?? 'N/A');
      await prefs.setString('phone', user['phone'] ?? 'N/A');
      await prefs.setString('department', user['department'] ?? 'N/A');
      await prefs.setString('custom_id', user['custom_id'] ?? 'FMB_USER_UNKNOWN');

      setState(() {
        _userData = {
          'name': user['full_name'] ?? 'User',
          'id': user['student_id'] ?? 'Unknown',
          'email': user['email'] ?? 'N/A',
          'phone': user['phone'] ?? 'N/A',
          'department': user['department'] ?? 'N/A',
        };
        _userQrData = user['custom_id'] ?? 'FMB_USER_UNKNOWN';
      });

      // Generate QR if not already saved
      await _loadQRFromPrefs();
      if (_qrImageBytes == null) await _generateAndSaveQR();
    } catch (e) {
      AppLogger.e('Failed to load user info: $e', tag: 'QRGeneratorScreen');
    }
  }

  // ACTUAL DOWNLOAD FUNCTIONALITY
// In your QR Generator Screen, update the _downloadQR method:

Future<void> _downloadQR() async {
  setState(() => _isDownloading = true);
  AppLogger.i('Downloading professional QR code', tag: 'QRGeneratorScreen');

  try {
    await QRDownloadService.downloadQRCode(
      qrData: _userQrData ?? 'FMB_USER_UNKNOWN',
      fileName: 'MyQRCode_${_userQrData?.split('_').last ?? 'unknown'}',
      userName: _userData['name'],
      userEmail: _userData['email'],
      qrImageBytes: _qrImageBytes,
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
    AppLogger.e('Failed to download QR code: $e', tag: 'QRGeneratorScreen');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to download QR code: ${e.toString()}'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  } finally {
    setState(() => _isDownloading = false);
  }
}

  Future<void> _shareQRWeb(Uint8List qrBytes) async {
    final fileName = 'MyQRCode_${_userQrData?.split('_').last ?? 'unknown'}.png';
    final xFile = XFile.fromData(
      qrBytes,
      name: fileName,
      mimeType: 'image/png',
    );
    await Share.shareXFiles([xFile], text: 'My Personal QR Code - Find My Belongings');
  }

  Future<void> _saveAndShareQR(Uint8List qrBytes) async {
    final directory = await getTemporaryDirectory();
    final fileName = 'MyQRCode_${_userQrData?.split('_').last ?? 'unknown'}.png';
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);
    
    await file.writeAsBytes(qrBytes);
    
    final xFile = XFile(filePath);
    await Share.shareXFiles(
      [xFile], 
      text: 'My Personal QR Code - Find My Belongings\nScan this code to contact me about lost items'
    );
  }

  // ACTUAL SHARE FUNCTIONALITY
  Future<void> _shareQR() async {
    AppLogger.i('Sharing QR code', tag: 'QRGeneratorScreen');

    try {
      Uint8List qrBytes;

      if (_qrImageBytes != null && !kIsWeb) {
        qrBytes = _qrImageBytes!;
      } else {
        final qrPainter = QrPainter(
          data: _userQrData ?? 'FMB_USER_UNKNOWN',
          version: QrVersions.auto,
          gapless: false,
          color: Colors.black,
          emptyColor: Colors.white,
        );

        final picData = await qrPainter.toImageData(300);
        qrBytes = picData!.buffer.asUint8List();
      }

      if (kIsWeb) {
        await _shareQRWeb(qrBytes);
      } else {
        await _saveAndShareQR(qrBytes);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('QR Code shared successfully!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      AppLogger.e('Failed to share QR code: $e', tag: 'QRGeneratorScreen');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share QR code: ${e.toString()}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  void _copyQRData() {
    Clipboard.setData(ClipboardData(text: _userQrData ?? 'FMB_USER_UNKNOWN'));

    AppLogger.i('QR data copied to clipboard', tag: 'QRGeneratorScreen');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('QR Data copied to clipboard!'),
        backgroundColor: AppColors.onSurfaceVariant,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showQRDetails() {
    showDialog(
      context: context,
      builder: (context) => QRDetailsDialog(
        qrData: _userQrData ?? 'FMB_USER_UNKNOWN',
        userData: _userData,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My QR Code',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onSurface,
        elevation: 0.5,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            onPressed: _showQRDetails,
            icon: const Icon(Icons.info_outline_rounded, size: 22),
            tooltip: 'QR Details',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 20),
                  _buildQRContainer(),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  _buildInstructions(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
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
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.onPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userData['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      _userData['id'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Your Personal QR Code',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Scan this code to contact you about lost items',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRContainer() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        children: [
          // QR Image
          if (!kIsWeb && _qrImageBytes != null)
            Image.memory(
              _qrImageBytes!,
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            )
          else
            SizedBox(
              width: 200,
              height: 200,
              child: QrImageView(
                data: _userQrData ?? "FMB_USER_UNKNOWN",
                version: QrVersions.auto,
                size: 200,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Colors.black,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Colors.black,
                ),
              ),
            ),

          const SizedBox(height: 16),

          // QR Data Display Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'QR Code ID',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _userQrData ?? 'FMB_USER_UNKNOWN',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _copyQRData,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.outlineVariant,
                    padding: const EdgeInsets.all(6),
                    minimumSize: const Size(36, 36),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon: Icons.download_rounded,
            label: 'Download',
            onPressed: _downloadQR,
            isLoading: _isDownloading,
            backgroundColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            icon: Icons.share_rounded,
            label: 'Share',
            onPressed: _shareQR,
            backgroundColor: AppColors.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
    required Color backgroundColor,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: isLoading
                  ? [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
                        ),
                      ),
                    ]
                  : [
                      Icon(icon, color: AppColors.onPrimary, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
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
            'How to Use Your QR Code',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          _buildInstructionStep(
            number: 1,
            title: 'Print & Attach',
            description: 'Print this QR code and attach it to your belongings',
          ),
          _buildInstructionStep(
            number: 2,
            title: 'If Item is Lost',
            description: 'Anyone can scan the code to contact you directly',
          ),
          _buildInstructionStep(
            number: 3,
            title: 'Secure Communication',
            description: 'Chat securely with the finder through the app',
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep({
    required int number,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// QR Details Dialog (keep the same as before)
class QRDetailsDialog extends StatelessWidget {
  final String qrData;
  final Map<String, dynamic> userData;

  const QRDetailsDialog({
    super.key,
    required this.qrData,
    required this.userData,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: AppColors.dialogBackground,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline_rounded, 
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                const Text(
                  'QR Code Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceVariant,
                    padding: const EdgeInsets.all(4),
                    minimumSize: const Size(32, 32),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailItem('QR Code ID', qrData),
            _buildDetailItem('User Name', userData['name']),
            _buildDetailItem('User ID', userData['id']),
            _buildDetailItem('Email', userData['email']),
            _buildDetailItem('Department', userData['department']),
            const SizedBox(height: 20),
            const Text(
              'This QR code contains your contact information. When scanned, it allows people to contact you securely through the app if they find your lost items.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Got it',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
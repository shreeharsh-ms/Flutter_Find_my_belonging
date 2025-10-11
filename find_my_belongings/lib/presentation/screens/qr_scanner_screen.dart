// lib/presentation/screens/qr_scanner_screen.dart
import 'package:flutter/material.dart';
import '../../core/logger.dart';
import 'package:flutter/material.dart';
import 'package:find_my_belongings/presentation/screens/what_did_you_find_screen.dart';
import '../../core/theme/qr_scanner_colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/services/fmb_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';


MobileScannerController cameraController = MobileScannerController();

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _showResultCard = false;
  bool _isScanning = false;

  // Scanned item data
  final Map<String, dynamic> _scannedItem = {
    'ownerName': 'Unknown',
    'ownerEmail': 'Unknown',
    'department': 'Unknown',
    'userId': 'Unknown',
    'ownerPhoto': null,
  };

  @override
  void initState() {
    super.initState();
    _loadLastScannedUser();
  }

  Future<void> _loadLastScannedUser() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _scannedItem['ownerName'] = prefs.getString('scanned_ownerName') ?? 'Unknown';
      _scannedItem['ownerEmail'] = prefs.getString('scanned_ownerEmail') ?? 'Unknown';
      _scannedItem['department'] = prefs.getString('scanned_department') ?? 'Unknown';
      _scannedItem['userId'] = prefs.getString('scanned_userId') ?? 'Unknown';
      _scannedItem['ownerPhoto'] = prefs.getString('scanned_ownerPhoto');
    });
  }

  String? _lastScannedCode;

  void _startScanning() async {
    setState(() {
      _isScanning = true;
    });
    _lastScannedCode = null;

    final scannedItem = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Scan QR Code'),
            backgroundColor: QRScannerColors.appBarBackground,
            foregroundColor: QRScannerColors.appBarTitle,
          ),
          body: MobileScanner(
            controller: cameraController,
            onDetect: (capture) async {
              if (capture.barcodes.isEmpty) return;

              final code = capture.barcodes.first.rawValue;
              if (code == null || code == _lastScannedCode) return;

              cameraController.stop();
              _lastScannedCode = code;

              try {
                if (code.startsWith('FMB_USER_')) {
                  final itemId = code.replaceFirst('FMB_USER_', '');
                  final fetchedItem = await FmbApi(baseUrl: "http://0.0.0.0:8000")
                      .fetchItemDetails(itemId);

                  if (fetchedItem != null) {
                    Navigator.pop(context, fetchedItem);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item not found'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                    cameraController.start();
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invalid QR Code!'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  cameraController.start();
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to fetch item details.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                cameraController.start();
              }
            },
          ),
        ),
      ),
    );

    if (scannedItem != null) {
      setState(() {
        _scannedItem['ownerName'] = scannedItem['ownerName'] ?? 'Unknown';
        _scannedItem['ownerEmail'] = scannedItem['ownerEmail'] ?? 'Unknown';
        _scannedItem['department'] = scannedItem['department'] ?? 'Unknown';
        _scannedItem['userId'] = scannedItem['userId'] ?? 'Unknown';
        _scannedItem['ownerPhoto'] = scannedItem['ownerPhoto'];
        _showResultCard = true;
      });
    }

    setState(() {
      _isScanning = false;
    });
  }

  void _closeResultCard() {
    setState(() {
      _showResultCard = false;
    });
  }
  void _contactOwner() async {
  AppLogger.i('Redirecting to WhatDidYouFind screen', tag: 'QRScannerScreen');

  final prefs = await SharedPreferences.getInstance();
  
  // Use the CORRECT key names that match what's stored in SharedPreferences
  final loggedUserName = prefs.getString('userName') ?? 'Unknown';
  final loggedUserEmail = prefs.getString('userEmail') ?? 'Unknown';
  final loggedUserId = prefs.getString('userId') ?? 'unknown_user_${DateTime.now().millisecondsSinceEpoch}';

  // Debug: print logged-in user info
  print('=== QR Scanner - Logged-in User Info ===');
  print('Name: $loggedUserName');
  print('Email: $loggedUserEmail');
  print('User ID: $loggedUserId');
  print('All available keys: ${prefs.getKeys()}');
  
  AppLogger.i('Logged-in User Info -> Name: $loggedUserName, Email: $loggedUserEmail, UserId: $loggedUserId', tag: 'QRScannerScreen');

  // Ensure scanned item has userId
  final scannedUserId = _scannedItem['userId'] ?? 'unknown_scanned_${DateTime.now().millisecondsSinceEpoch}';

  // Debug: print scanned owner info
  print('=== QR Scanner - Scanned Owner Info ===');
  print('Name: ${_scannedItem['ownerName']}');
  print('Email: ${_scannedItem['ownerEmail']}');
  print('Department: ${_scannedItem['department']}');
  print('User ID: $scannedUserId');
  AppLogger.i('Scanned Owner Info -> Name: ${_scannedItem['ownerName']}, Email: ${_scannedItem['ownerEmail']}, Department: ${_scannedItem['department']}, UserId: $scannedUserId', tag: 'QRScannerScreen');

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => WhatDidYouFindScreen(
        scannedOwner: {
          'ownerName': _scannedItem['ownerName'],
          'ownerEmail': _scannedItem['ownerEmail'],
          'userId': scannedUserId,
          'department': _scannedItem['department'],
        },
        loggedUser: {
          'userName': loggedUserName,  // This will now be "rosmia renoj"
          'userEmail': loggedUserEmail, // This will now be "rosmia@gmail.com"
          'userId': loggedUserId,       // This will now be "FMB_USER_0c0a0c1b"
          'department': 'Unknown Department', // You can add this to SharedPreferences later
        },
      ),
    ),
  );
}
  void _markAsFound() {
    AppLogger.i('Marking item as found', tag: 'QRScannerScreen');
    setState(() {
      _showResultCard = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item marked as found!'),
        backgroundColor: QRScannerColors.successSnackBar,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QRScannerColors.background,
      appBar: AppBar(
        title: const Text(
          'Scan QR Code',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: QRScannerColors.appBarTitle,
          ),
        ),
        backgroundColor: QRScannerColors.appBarBackground,
        foregroundColor: QRScannerColors.appBarTitle,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            color: QRScannerColors.surface,
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                
                _buildScannerFrame(),
                
                const Spacer(flex: 1),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'Position the QR code within the frame to scan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: QRScannerColors.bodyText,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 32),
                
                _buildSimulateButton(),
                
                const Spacer(flex: 2),
                
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Text(
                    'Scan any Find My Belongings QR code',
                    style: TextStyle(
                      fontSize: 14,
                      color: QRScannerColors.footerText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_showResultCard) _buildResultCard(),
        ],
      ),
    );
  }

  Widget _buildScannerFrame() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        color: QRScannerColors.scannerFrameBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: QRScannerColors.scannerFrameShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: QRScannerColors.scannerFrameBorder,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          _buildScannerCorners(),
          
          if (_isScanning) _buildScanningAnimation(),
          
          if (!_isScanning)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 56,
                    color: QRScannerColors.scannerIcon,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Ready to Scan',
                    style: TextStyle(
                      fontSize: 14,
                      color: QRScannerColors.scannerText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScannerCorners() {
    const cornerSize = 32.0;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          child: CustomPaint(
            size: const Size(cornerSize, cornerSize),
            painter: _ScannerCornerPainter(corner: Corner.topLeft),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: CustomPaint(
            size: const Size(cornerSize, cornerSize),
            painter: _ScannerCornerPainter(corner: Corner.topRight),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          child: CustomPaint(
            size: const Size(cornerSize, cornerSize),
            painter: _ScannerCornerPainter(corner: Corner.bottomLeft),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: CustomPaint(
            size: const Size(cornerSize, cornerSize),
            painter: _ScannerCornerPainter(corner: Corner.bottomRight),
          ),
        ),
      ],
    );
  }

  Widget _buildScanningAnimation() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return Positioned(
          top: value * 260 - 2,
          left: 16,
          right: 16,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  QRScannerColors.scannerAnimation,
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSimulateButton() {
    return Container(
      width: 200,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: QRScannerColors.primaryButtonShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: QRScannerColors.primaryButton,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: _startScanning,
          borderRadius: BorderRadius.circular(14),
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Scan QR',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: QRScannerColors.resultCardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: QRScannerColors.resultCardShadow,
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: QRScannerColors.dragHandle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: QRScannerColors.ownerIconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        color: QRScannerColors.ownerIcon,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _scannedItem['ownerName'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: QRScannerColors.titleText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _scannedItem['ownerEmail'],
                            style: const TextStyle(
                              fontSize: 14,
                              color: QRScannerColors.infoText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: QRScannerColors.infoCardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: QRScannerColors.infoCardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'User Details',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: QRScannerColors.titleText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow('Name', _scannedItem['ownerName']),
                      _buildInfoRow('Email', _scannedItem['ownerEmail']),
                      _buildInfoRow('Department', _scannedItem['department']),
                      _buildInfoRow('User ID', _scannedItem['userId']),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _markAsFound,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: QRScannerColors.secondaryButtonBorder),
                        ),
                        child: Text(
                          'Mark Found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: QRScannerColors.secondaryButtonText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _contactOwner,
                        style: FilledButton.styleFrom(
                          backgroundColor: QRScannerColors.primaryButton,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Message',
                          style: TextStyle(
                            fontSize: 16,
                            color: QRScannerColors.primaryButtonText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: QRScannerColors.infoText,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: QRScannerColors.valueText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum Corner { topLeft, topRight, bottomLeft, bottomRight }

class _ScannerCornerPainter extends CustomPainter {
  final Corner corner;

  const _ScannerCornerPainter({required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = QRScannerColors.scannerCorners
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const cornerLength = 16.0;
    switch (corner) {
      case Corner.topLeft:
        canvas.drawLine(
          Offset(0, cornerLength),
          const Offset(0, 0),
          paint,
        );
        canvas.drawLine(
          const Offset(0, 0),
          Offset(cornerLength, 0),
          paint,
        );
        break;

      case Corner.topRight:
        canvas.drawLine(
          Offset(size.width - cornerLength, 0),
          Offset(size.width, 0),
          paint,
        );
        canvas.drawLine(
          Offset(size.width, 0),
          Offset(size.width, cornerLength),
          paint,
        );
        break;

      case Corner.bottomLeft:
        canvas.drawLine(
          Offset(0, size.height - cornerLength),
          Offset(0, size.height),
          paint,
        );
        canvas.drawLine(
          Offset(0, size.height),
          Offset(cornerLength, size.height),
          paint,
        );
        break;

      case Corner.bottomRight:
        canvas.drawLine(
          Offset(size.width - cornerLength, size.height),
          Offset(size.width, size.height),
          paint,
        );
        canvas.drawLine(
          Offset(size.width, size.height),
          Offset(size.width, size.height - cornerLength),
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
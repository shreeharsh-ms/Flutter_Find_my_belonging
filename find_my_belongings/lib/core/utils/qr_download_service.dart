import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class QRDownloadService {
  static Future<void> downloadQRCode({
    required String qrData,
    required String fileName,
    required String userName,
    required String userEmail,
    Uint8List? qrImageBytes,
  }) async {
    try {
      // Generate premium QR code with professional design
      final Uint8List premiumQRBytes = await _generatePremiumQR(
        qrData: qrData,
        userName: userName,
        userEmail: userEmail,
        qrImageBytes: qrImageBytes,
      );

      if (kIsWeb) {
        // For web - use share functionality
        await _shareQRWeb(premiumQRBytes, fileName);
      } else {
        // For mobile - save to device and share
        await _saveAndShareQR(premiumQRBytes, fileName);
      }
    } catch (e) {
      throw Exception('Failed to download QR code: $e');
    }
  }

  static Future<Uint8List> _generatePremiumQR({
    required String qrData,
    required String userName,
    required String userEmail,
    Uint8List? qrImageBytes,
  }) async {
    // Create a picture recorder for drawing
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    // Define dimensions - Premium card size
    const double width = 700;
    const double height = 900;
    const double qrSize = 380;
    const double cornerRadius = 24;

    // Draw premium background with gradient
    final Rect backgroundRect = Rect.fromLTWH(0, 0, width, height);
    final Paint backgroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFF8FAFC),
          const Color(0xFFF1F5F9),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(backgroundRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(backgroundRect, Radius.circular(cornerRadius)),
      backgroundPaint,
    );

    // Draw premium border
    final Paint borderPaint = Paint()
      ..color = const Color(0xFF10B981) // Emerald green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 2, width - 4, height - 4),
        Radius.circular(cornerRadius),
      ),
      borderPaint,
    );

    // Draw decorative corner accents
    _drawPremiumCorners(canvas, width, height);

    // Draw header with gradient and icon
    _drawPremiumHeader(canvas, width);

    // Draw QR code section with premium styling
    final double qrX = (width - qrSize) / 2;
    final double qrY = 180;

    // Draw QR code container with shadow effect
    _drawQRContainer(canvas, qrX, qrY, qrSize);

    // Get QR code image
    Uint8List qrBytes;
    if (qrImageBytes != null && !kIsWeb) {
      qrBytes = qrImageBytes;
    } else {
      final qrPainter = QrPainter(
        data: qrData,
        version: QrVersions.auto,
        gapless: false,
        color: Colors.black,
        emptyColor: Colors.white,
      );
      final picData = await qrPainter.toImageData(400);
      qrBytes = picData!.buffer.asUint8List();
    }

    // Draw QR code image
    final ui.Codec codec = await ui.instantiateImageCodec(qrBytes);
    final ui.FrameInfo frame = await codec.getNextFrame();
    canvas.drawImageRect(
      frame.image,
      Rect.fromLTWH(0, 0, frame.image.width.toDouble(), frame.image.height.toDouble()),
      Rect.fromLTWH(qrX + 10, qrY + 10, qrSize - 20, qrSize - 20), // Slightly smaller for padding
      Paint(),
    );

    // Draw user information section
    _drawPremiumUserInfo(canvas, width, height, userName, userEmail, qrData);

    // Draw premium footer
    _drawPremiumFooter(canvas, width, height);

    // Convert to image
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(width.toInt(), height.toInt());
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    return byteData!.buffer.asUint8List();
  }

  static void _drawPremiumCorners(Canvas canvas, double width, double height) {
    const double cornerSize = 30;
    const double cornerOffset = 15;
    final Paint cornerPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw decorative corner dots
    final Paint dotPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.fill;

    // Corner dots
    canvas.drawCircle(Offset(cornerOffset, cornerOffset), 4, dotPaint);
    canvas.drawCircle(Offset(width - cornerOffset, cornerOffset), 4, dotPaint);
    canvas.drawCircle(Offset(cornerOffset, height - cornerOffset), 4, dotPaint);
    canvas.drawCircle(Offset(width - cornerOffset, height - cornerOffset), 4, dotPaint);
  }

  static void _drawPremiumHeader(Canvas canvas, double width) {
    // Draw header background with gradient
    final Rect headerRect = Rect.fromLTWH(0, 0, width, 120);
    final Paint headerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981).withOpacity(0.1),
          const Color(0xFF059669).withOpacity(0.05),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(headerRect);
    
    canvas.drawRect(headerRect, headerPaint);

    // Draw app icon with gradient
    final Paint iconPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981),
          const Color(0xFF059669),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: Offset(width / 2, 50), radius: 20));
    
    canvas.drawCircle(Offset(width / 2, 50), 20, iconPaint);

    // Draw icon inside
    final Paint iconInnerPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(width / 2, 50), 8, iconInnerPaint);

    // Draw app name with premium typography
    final TextPainter appNamePainter = TextPainter(
      text: const TextSpan(
        text: 'Find My Belongings',
        style: TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 26,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter', // Premium font
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    appNamePainter.layout(maxWidth: width);
    appNamePainter.paint(canvas, Offset((width - appNamePainter.width) / 2, 75));

    // Draw premium tagline
    final TextPainter taglinePainter = TextPainter(
      text: const TextSpan(
        text: 'PREMIUM ITEM RECOVERY SYSTEM',
        style: TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    taglinePainter.layout(maxWidth: width);
    taglinePainter.paint(canvas, Offset((width - taglinePainter.width) / 2, 105));
  }

  static void _drawQRContainer(Canvas canvas, double qrX, double qrY, double qrSize) {
    // Draw QR container with shadow and border
    final Rect qrContainerRect = Rect.fromLTWH(qrX, qrY, qrSize, qrSize);
    
    // Shadow effect
    final Paint shadowPaint = Paint()
      ..color = const Color(0xFF000000).withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(qrContainerRect, const Radius.circular(16)),
      shadowPaint,
    );

    // Main container
    final Paint containerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(qrContainerRect, const Radius.circular(16)),
      containerPaint,
    );

    // Border
    final Paint borderPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(qrContainerRect, const Radius.circular(16)),
      borderPaint,
    );

    // Inner accent border
    final Paint accentPaint = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(qrX + 4, qrY + 4, qrSize - 8, qrSize - 8),
        const Radius.circular(12),
      ),
      accentPaint,
    );
  }

  static void _drawPremiumUserInfo(
    Canvas canvas, 
    double width, 
    double height, 
    String userName, 
    String userEmail,
    String qrData,
  ) {
    const double infoY = 600;

    // Draw user info container
    final Rect infoRect = Rect.fromLTWH(40, infoY - 20, width - 80, 140);
    final Paint infoPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(infoRect, const Radius.circular(16)),
      infoPaint,
    );

    // Container border
    final Paint infoBorderPaint = Paint()
      ..color = const Color(0xFFF3F4F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(infoRect, const Radius.circular(16)),
      infoBorderPaint,
    );

    // Draw user name with premium styling
    final TextPainter namePainter = TextPainter(
      text: TextSpan(
        text: userName.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF111827),
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    namePainter.layout(maxWidth: width - 100);
    namePainter.paint(canvas, Offset((width - namePainter.width) / 2, infoY));

    // Draw user email
    final TextPainter emailPainter = TextPainter(
      text: TextSpan(
        text: userEmail,
        style: const TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    emailPainter.layout(maxWidth: width - 100);
    emailPainter.paint(canvas, Offset((width - emailPainter.width) / 2, infoY + 35));

    // Draw QR ID with badge style
    final TextPainter qrIdPainter = TextPainter(
      text: TextSpan(
        text: 'ID: ${qrData.split('_').last}',
        style: const TextStyle(
          color: Color(0xFF10B981),
          fontSize: 13,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
          letterSpacing: 1.0,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    qrIdPainter.layout(maxWidth: width - 100);
    qrIdPainter.paint(canvas, Offset((width - qrIdPainter.width) / 2, infoY + 65));

    // Draw decorative line under QR ID
    final Paint linePaint = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    canvas.drawLine(
      Offset((width - 150) / 2, infoY + 85),
      Offset((width + 150) / 2, infoY + 85),
      linePaint,
    );
  }

  static void _drawPremiumFooter(Canvas canvas, double width, double height) {
    final double footerY = height - 100;

    // Draw footer background
    final Rect footerRect = Rect.fromLTWH(0, footerY, width, 100);
    final Paint footerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF10B981).withOpacity(0.05),
          const Color(0xFF059669).withOpacity(0.02),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(footerRect);
    
    canvas.drawRect(footerRect, footerPaint);

    // Draw instructions
    final TextPainter instructionPainter = TextPainter(
      text: const TextSpan(
        text: 'Scan to securely contact owner about lost items',
        style: TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    instructionPainter.layout(maxWidth: width - 80);
    instructionPainter.paint(canvas, Offset((width - instructionPainter.width) / 2, footerY + 15));

    // Draw website with icon
    final TextPainter websitePainter = TextPainter(
      text: const TextSpan(
        text: '🌐 findmybelongings.app',
        style: TextStyle(
          color: Color(0xFF9CA3AF),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    websitePainter.layout(maxWidth: width - 80);
    websitePainter.paint(canvas, Offset((width - websitePainter.width) / 2, footerY + 40));

    // Draw copyright
    final TextPainter copyrightPainter = TextPainter(
      text: TextSpan(
        text: '© ${DateTime.now().year} Find My Belongings • Premium Service',
        style: const TextStyle(
          color: Color(0xFFD1D5DB),
          fontSize: 10,
          fontWeight: FontWeight.w400,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    copyrightPainter.layout(maxWidth: width - 80);
    copyrightPainter.paint(canvas, Offset((width - copyrightPainter.width) / 2, footerY + 65));
  }

  static Future<void> _shareQRWeb(Uint8List qrBytes, String fileName) async {
    final xFile = XFile.fromData(
      qrBytes,
      name: '$fileName.png',
      mimeType: 'image/png',
    );
    await Share.shareXFiles(
      [xFile], 
      text: 'My Premium QR Code - Find My Belongings\nProfessional item recovery system'
    );
  }

  static Future<void> _saveAndShareQR(Uint8List qrBytes, String fileName) async {
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/$fileName.png';
    final file = File(filePath);
    
    await file.writeAsBytes(qrBytes);
    
    final xFile = XFile(filePath);
    await Share.shareXFiles(
      [xFile], 
      text: 'My Premium QR Code - Find My Belongings\nProfessional item recovery and contact system'
    );
  }
}
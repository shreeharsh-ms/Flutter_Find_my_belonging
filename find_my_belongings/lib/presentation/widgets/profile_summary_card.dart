import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/theme/app_colors.dart';


// Add this import at the top if not already there
import 'dart:convert';
import 'dart:typed_data';
import '../screens/qr_generator_screen.dart'; // Import the QR generator screen

class ProfileSummaryCard extends StatelessWidget {
  final String userName;
  final String userId;
  final String userEmail;
  final String? profileImage;
  final VoidCallback onEditProfile;
  final VoidCallback onDownloadQR;

  const ProfileSummaryCard({
    super.key,
    required this.userName,
    required this.userId,
    required this.userEmail,
    this.profileImage,
    required this.onEditProfile,
    required this.onDownloadQR,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primaryContainer.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outline.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          // User Info Row
          Row(
            children: [
              // Profile Image
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  image: profileImage != null
                      ? DecorationImage(
                          image: AssetImage(profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: profileImage == null
                    ? const Icon(
                        Icons.person_rounded,
                        color: AppColors.onPrimary,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // User Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userId,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      userEmail,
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
          const SizedBox(height: 16),
          // QR Code Section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                // QR Code - Now with actual data
                _buildQRCodeSection(context),
                const SizedBox(height: 12),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onDownloadQR,
                        icon: const Icon(
                          Icons.download_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        label: const Text(
                          'Download',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          side: const BorderSide(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          // Navigate to QR Generator Screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QRGeneratorScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.qr_code_2_rounded,
                          size: 16,
                          color: AppColors.onPrimary,
                        ),
                        label: const Text(
                          'View QR',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeSection(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _loadQRData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(height: 8),
                Text(
                  'Loading...',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QRGeneratorScreen()),
              );
            },
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 32,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'View QR',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final qrData = snapshot.data!;
        final qrBytes = qrData['qrBytes'];
        final qrText = qrData['qrText'];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QRGeneratorScreen()),
            );
          },
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: qrBytes != null && !kIsWeb
                  ? Image.memory(
                      qrBytes,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    )
                  : QrImageView(
                      data: qrText ?? "FMB_USER_UNKNOWN",
                      version: QrVersions.auto,
                      size: 100,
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
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>> _loadQRData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get QR data from SharedPreferences
      final qrBase64 = prefs.getString('user_qr');
      final customId = prefs.getString('custom_id');
      final qrText = customId ?? "FMB_USER_UNKNOWN";

      Uint8List? qrBytes;
      if (qrBase64 != null) {
        qrBytes = base64Decode(qrBase64);
      }

      return {
        'qrBytes': qrBytes,
        'qrText': qrText,
      };
    } catch (e) {
      return {
        'qrBytes': null,
        'qrText': "FMB_USER_UNKNOWN",
      };
    }
  }
}
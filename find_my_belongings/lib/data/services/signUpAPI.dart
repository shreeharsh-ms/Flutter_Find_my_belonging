import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class ApiService {
  static const String baseUrl = 'http://10.101.221.152:8000';

  static Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? alternateEmail,
    String? studentId,
    String? department,
    String? organization,
    String? address,
    String? profileImage,
  }) async {
    final url = Uri.parse('$baseUrl/signup');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "full_name": fullName,
        "email": email,
        "password": password,
        "phone": phone,
        "alternate_email": alternateEmail,
        "student_id": studentId,
        "department": department,
        "organization": organization,
        "address": address,
        "profile_image": profileImage
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      final qrBase64 = data['qr_code'];
      final customId = data['custom_id']; // <-- new field

      // Save token, QR code, and custom_id locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('qr_code', qrBase64);
      await prefs.setString('custom_id', customId);

      // Optional: Save QR as a file
      await _saveQrToFile(qrBase64);

      return {"success": true, "data": data};
    } else {
      return {
        "success": false,
        "message": jsonDecode(response.body)['msg'] ?? 'Signup failed'
      };
    }
  }

  // Optional: Save QR code as PNG file for offline use
  static Future<void> _saveQrToFile(String qrBase64) async {
    try {
      final bytes = base64Decode(qrBase64);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/user_qr.png');
      await file.writeAsBytes(bytes);
      print('QR code saved locally at: ${file.path}');
    } catch (e) {
      print('Failed to save QR code: $e');
    }
  }

  // Add login function
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      final qrBase64 = data['qr_code'];
      final customId = data['custom_id']; // <-- new field

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('qr_code', qrBase64);
      await prefs.setString('custom_id', customId);

      return {"success": true, "data": data};
    } else {
      return {
        "success": false,
        "message": jsonDecode(response.body)['msg'] ?? 'Login failed'
      };
    }
  }
}

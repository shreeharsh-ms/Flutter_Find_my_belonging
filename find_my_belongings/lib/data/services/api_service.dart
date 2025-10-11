import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.101.221.152:8000';

  /// Login API with proper user data caching
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/login');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Print the data to console for debugging
        print("Login response data: $data");

        // Store all user data locally
        final prefs = await SharedPreferences.getInstance();
        
        // Store token
        await prefs.setString('token', data['token']);
        
        // Store userId
        if (data.containsKey('userId') && data['userId'] != null) {
          await prefs.setString('userId', data['userId'].toString());
          print("Stored userId: ${data['userId'].toString()}");
        }
        
        // Store user name - THIS IS WHAT YOU'RE MISSING
        if (data.containsKey('full_name') && data['full_name'] != null) {
          await prefs.setString('userName', data['full_name'].toString());
          print("Stored userName: ${data['full_name'].toString()}");
        } else {
          // Fallback: use email as name
          await prefs.setString('userName', email.split('@')[0]);
          print("Stored fallback userName: ${email.split('@')[0]}");
        }
        
        // Store user email - THIS IS WHAT YOU'RE MISSING
        await prefs.setString('userEmail', email);
        print("Stored userEmail: $email");

        // Store QR code
        if (data.containsKey('qr_code') && data['qr_code'] != null) {
          await prefs.setString('user_qr', data['qr_code']);
          print("Stored QR code");
        }

        // Debug: Print all stored data
        print("All stored SharedPreferences:");
        print("- token: ${prefs.getString('token')}");
        print("- userId: ${prefs.getString('userId')}");
        print("- userName: ${prefs.getString('userName')}");
        print("- userEmail: ${prefs.getString('userEmail')}");
        print("- user_qr: ${prefs.getString('user_qr')?.substring(0, 50)}...");

        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['msg'] ?? 'Invalid credentials',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  /// Fetch dashboard API
  static Future<Map<String, dynamic>> fetchDashboard(String token) async {
    try {
      final url = Uri.parse('$baseUrl/dashboard');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        // Invalid or expired token, remove stored token
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('token');
        return {'success': false, 'message': 'Unauthorized. Please log in again.'};
      } else {
        return {'success': false, 'message': 'Failed to load dashboard'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Debug method to check stored data
  static Future<void> debugStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    print("=== DEBUG: Stored SharedPreferences ===");
    print("token: ${prefs.getString('token')}");
    print("userId: ${prefs.getString('userId')}");
    print("userName: ${prefs.getString('userName')}");
    print("userEmail: ${prefs.getString('userEmail')}");
    print("user_qr: ${prefs.getString('user_qr') != null ? 'Exists' : 'NULL'}");
    print("All keys: ${prefs.getKeys()}");
    print("======================================");
  }
}
// lib/core/api/report_found_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:find_my_belongings/core/logger.dart';

class FoundItemReportApi {
  static const String baseUrl = 'http://localhost:8000'; // Change to your backend URL

  // Submit found item report
  static Future<Map<String, dynamic>> submitFoundItemReport({
    required String token,
    required Map<String, dynamic> reportData,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/found_items/report');
      
      AppLogger.i('Submitting found item report: ${reportData['item_name']}', tag: 'FoundItemAPI');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(reportData),
      );

      AppLogger.i('Response status: ${response.statusCode}', tag: 'FoundItemAPI');
      AppLogger.i('Response body: ${response.body}', tag: 'FoundItemAPI');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['msg'] ?? 'Report submitted successfully',
          'report_id': data['report_id'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['msg'] ?? 'Failed to submit report',
          'error': errorData['error'],
        };
      }
    } catch (e) {
      AppLogger.e('Error submitting found item report: $e', tag: 'FoundItemAPI');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Get found item reports for current user
  static Future<Map<String, dynamic>> getMyFoundItemReports(String token) async {
    try {
      final url = Uri.parse('$baseUrl/found_items/my_reports');
      
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'reports': data['reports'] ?? [],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['msg'] ?? 'Failed to fetch reports',
        };
      }
    } catch (e) {
      AppLogger.e('Error fetching found item reports: $e', tag: 'FoundItemAPI');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  // Helper method to prepare report data
  static Map<String, dynamic> prepareReportData({
    required Map<String, dynamic> itemDetails,
    required Map<String, dynamic> userInfo,
    required Map<String, dynamic> itemOwnerInfo,
    required String message,
    String? imageBase64,
    required String location,
  }) {
    return {
      'item_name': itemDetails['name'] ?? 'Unknown Item',
      'item_category': itemDetails['category'] ?? 'Other',
      'item_description': message,
      'found_location': location,
      'found_date_time': DateTime.now().toIso8601String(),
      'finder_info': {
        'finder_id': userInfo['userId'],
        'finder_name': userInfo['name'],
        'finder_email': userInfo['email'],
        'finder_department': userInfo['department'],
        'finder_phone': userInfo['phone'],
      },
      'owner_info': {
        'owner_id': itemOwnerInfo['userId'],
        'owner_name': itemOwnerInfo['name'],
        'owner_email': itemOwnerInfo['email'],
        'owner_department': itemOwnerInfo['department'],
        'owner_phone': itemOwnerInfo['phone'],
      },
      'evidence_image': imageBase64, // Base64 encoded image
      'status': 'reported', // reported, contacted, returned, closed
    };
  }
}
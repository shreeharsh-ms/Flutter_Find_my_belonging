import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LostItemsApi {
  static const String baseUrl = 'http://0.0.0.0:8000';
  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Report lost item
  Future<Map<String, dynamic>> reportLostItem({
    required String itemName,
    required String colorFeatures,
    required String location,
    required String circumstances,
    String? brandModel,
    String? serialNumber,
    String? approximateValue,
    String? lastSeen,
    String? identifiableMarks,
    String? witnesses,
    String? previousReports,
    String? lossDateTime,
    bool declarationAccepted = false,
    List<String> attachedPhotos = const [],
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/lost_items/report'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'item_name': itemName,
          'color_features': colorFeatures,
          'location': location,
          'circumstances': circumstances,
          'brand_model': brandModel,
          'serial_number': serialNumber,
          'approximate_value': approximateValue,
          'last_seen': lastSeen,
          'identifiable_marks': identifiableMarks,
          'witnesses': witnesses,
          'previous_reports': previousReports,
          'loss_date_time': lossDateTime,
          'declaration_accepted': declarationAccepted,
          'attached_photos': attachedPhotos,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('✅ Lost item report submitted successfully: $data');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to submit lost item report');
      }
    } catch (e) {
      print('❌ Error reporting lost item: $e');
      rethrow;
    }
  }

  // Get user's lost items
  Future<List<dynamic>> getMyLostReports() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/lost_items/my_reports'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reports'] ?? [];
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to fetch lost reports');
      }
    } catch (e) {
      print('❌ Error fetching lost reports: $e');
      rethrow;
    }
  }

  // Get specific lost item details
  Future<Map<String, dynamic>> getLostItemDetails(String reportId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/lost_items/$reportId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to fetch lost item details');
      }
    } catch (e) {
      print('❌ Error fetching lost item details: $e');
      rethrow;
    }
  }

  // Mark item as found
  Future<Map<String, dynamic>> markAsFound(String reportId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/lost_items/$reportId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': 'found',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Item marked as found: $data');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to mark item as found');
      }
    } catch (e) {
      print('❌ Error marking item as found: $e');
      rethrow;
    }
  }

  // Delete lost item report
  Future<Map<String, dynamic>> deleteLostItem(String reportId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/lost_items/$reportId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Lost item deleted: $data');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to delete lost item');
      }
    } catch (e) {
      print('❌ Error deleting lost item: $e');
      rethrow;
    }
  }
}
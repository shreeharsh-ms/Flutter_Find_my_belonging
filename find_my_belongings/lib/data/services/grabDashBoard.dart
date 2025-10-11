import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.101.221.152:8000'; // or your LAN IP for web

  static Future<Map<String, dynamic>> fetchDashboard(String token) async {
    final url = Uri.parse('$baseUrl/dashboard');

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      // Token expired or invalid
      return {'error': 'Unauthorized. Please log in again.'};
    } else {
      throw Exception('Failed to load dashboard: ${response.body}');
    }
  }
}

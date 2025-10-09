import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:5000';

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
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {
        "success": false,
        "message": jsonDecode(response.body)['msg'] ?? 'Signup failed'
      };
    }
  }
}

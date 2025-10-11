import 'dart:convert';
import 'package:http/http.dart' as http;

class FmbApi {
  final String baseUrl;

  FmbApi({required this.baseUrl});

  /// Fetch user details from scanned QR code
  Future<Map<String, dynamic>?> fetchItemDetails(String customId) async {
    final url = Uri.parse('$baseUrl/get_item?custom_id=$customId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print("❌ Error ${response.statusCode}: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Exception while fetching item details: $e");
      return null;
    }
  }
}

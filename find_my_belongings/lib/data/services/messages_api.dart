import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MessagesApi {
  final String baseUrl;

  MessagesApi({this.baseUrl = "http://10.101.221.152:8000"});

  String? _token;

  void setToken(String token) {
    _token = token;
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  /// Fetch all chats for the logged-in user
  Future<List<Map<String, dynamic>>> getChats() async {
    await loadToken();

    final url = Uri.parse('$baseUrl/chats');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((chat) {
        return {
          "chat_id": chat['chat_id'],
          "last_message": chat['last_message'],
          "sender_id": chat['sender_id'],
          "receiver_id": chat['receiver_id'],
          "timestamp": chat['timestamp'],
        };
      }).toList();
    } else {
      throw Exception('Failed to load chats: ${response.statusCode} - ${response.body}');
    }
  }

  /// Fetch messages for a specific chat
  Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    await loadToken();

    final url = Uri.parse('$baseUrl/messages/$chatId');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((msg) {
        return {
          "sender_id": msg['sender_id'],
          "receiver_id": msg['receiver_id'],
          "message": msg['message'],
          "timestamp": msg['timestamp'],
        };
      }).toList();
    } else {
      throw Exception('Failed to load messages: ${response.statusCode} - ${response.body}');
    }
  }

  /// Get user info by user ID
  Future<Map<String, dynamic>> getUserInfo(String userId) async {
    final url = Uri.parse('$baseUrl/get_item?custom_id=$userId');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get user info: ${response.statusCode} - ${response.body}');
    }
  }

  /// Send a message
  Future<void> sendMessage({
    required String chatId,
    required String receiverId,
    required String message,
  }) async {
    await loadToken();

    final url = Uri.parse('$baseUrl/messages/send');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        "chat_id": chatId,
        "receiver_id": receiverId,
        "message": message,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to send message: ${response.statusCode} - ${response.body}');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatApi {
  final String baseUrl;
  IO.Socket? _socket;
  Function(Map<String, dynamic>)? _onNewMessage;
  Function(String, bool)? _onTyping;
  bool _isConnected = false;
  String? _currentChatId;

  ChatApi({this.baseUrl = "http://10.101.221.152:8000"});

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

  // WebSocket Methods - FIXED VERSION
  void connectToChat(String chatId) {
    try {
      print('Connecting to WebSocket for chat: $chatId');
      
      // Disconnect existing socket if any
      disconnect();

      _currentChatId = chatId;

      // Create socket with proper configuration
      _socket = IO.io(
        baseUrl,
        IO.OptionBuilder()
          .setTransports(['websocket', 'polling']) // Allow both
          .enableAutoConnect() // Auto connect
          .setExtraHeaders({'Authorization': 'Bearer $_token'}) // Add auth header
          .build(),
      );

      // Set up event handlers
      _socket!.onConnect((_) {
        print('✅ WebSocket Connected successfully!');
        _isConnected = true;
        
        // Join the chat room
        _socket!.emit('join_chat', {'chat_id': chatId});
        print('Joined chat room: $chatId');
      });

      _socket!.onDisconnect((_) {
        print('❌ WebSocket Disconnected');
        _isConnected = false;
      });

      _socket!.onError((error) {
        print('❌ WebSocket Error: $error');
      });

      _socket!.on('new_message', (data) {
        print('📨 Received new message via WebSocket: $data');
        if (_onNewMessage != null && data != null) {
          try {
            _onNewMessage!(Map<String, dynamic>.from(data));
          } catch (e) {
            print('Error processing new_message: $e');
          }
        }
      });

      _socket!.on('user_typing', (data) {
        print('✍️ User typing: $data');
        if (_onTyping != null && data != null) {
          try {
            final dataMap = Map<String, dynamic>.from(data);
            _onTyping!(dataMap['user_id'], dataMap['is_typing']);
          } catch (e) {
            print('Error processing typing event: $e');
          }
        }
      });

      _socket!.on('user_joined', (data) {
        print('👤 User joined: $data');
      });

      // Manually connect if not auto-connected
      if (!_socket!.connected) {
        _socket!.connect();
      }

    } catch (e) {
      print('❌ Error connecting to WebSocket: $e');
    }
  }

  void disconnect() {
    if (_socket != null) {
      print('Disconnecting WebSocket...');
      _socket!.disconnect();
      _socket!.clearListeners();
      _socket = null;
    }
    _isConnected = false;
    _currentChatId = null;
  }

  void setMessageHandler(Function(Map<String, dynamic>) onNewMessage) {
    _onNewMessage = onNewMessage;
  }

  void setTypingHandler(Function(String, bool) onTyping) {
    _onTyping = onTyping;
  }

  void sendTypingStatus(String chatId, String userId, bool isTyping) {
    if (_isConnected && _socket != null) {
      _socket!.emit('typing', {
        'chat_id': chatId,
        'user_id': userId,
        'is_typing': isTyping,
      });
      print('Sent typing status: $isTyping for chat: $chatId');
    } else {
      print('WebSocket not connected, cannot send typing status');
    }
  }

  // REST API Methods
  Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    await loadToken();

    final url = Uri.parse('$baseUrl/messages/$chatId');
    print('Fetching messages from: $url');
    
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      print('Fetched ${data.length} messages');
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

  Future<void> sendMessage({
    required String chatId,
    required String receiverId,
    required String message,
  }) async {
    await loadToken();

    final url = Uri.parse('$baseUrl/messages/send');
    print('Sending message to: $url');
    
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        "chat_id": chatId,
        "receiver_id": receiverId,
        "message": message,
      }),
    );

    if (response.statusCode == 201) {
      print('✅ Message sent successfully');
      final responseData = jsonDecode(response.body);
      print('Response: $responseData');
    } else {
      throw Exception('Failed to send message: ${response.statusCode} - ${response.body}');
    }
  }

  bool get isConnected => _isConnected;
  String? get currentChatId => _currentChatId;
}
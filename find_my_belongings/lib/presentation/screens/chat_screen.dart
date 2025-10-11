import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/chat_api.dart';
import 'dart:async';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final Map<String, dynamic> scannedOwner;
  final Map<String, dynamic> loggedUser;

  const ChatScreen({
    super.key,
    required this.item,
    required this.scannedOwner,
    required this.loggedUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];
  late ChatApi _chatApi;
  String? _chatId;
  bool _isLoading = true;
  bool _isSending = false;
  String? _loggedUserId;
  bool _isTyping = false;
  String? _typingUserId;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _chatApi = ChatApi(baseUrl: "http://10.101.221.152:8000");
    _loadTokenAndMessages();
  }

  @override
  void dispose() {
    _chatApi.disconnect();
    _typingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTokenAndMessages() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final token = prefs.getString("token");
      
      if (token == null) {
        print("❌ No JWT token found");
        setState(() => _isLoading = false);
        return;
      }

      _chatApi.setToken(token);
      
      _loggedUserId = prefs.getString('userId') ?? "";
      print("👤 Logged-in userId: $_loggedUserId");

      final scannedUserId = widget.scannedOwner['userId']?.toString() ?? "";
      print("👤 Scanned owner userId: $scannedUserId");

      if (_loggedUserId!.isEmpty || scannedUserId.isEmpty) {
        print("❌ One of the IDs is missing");
        setState(() => _isLoading = false);
        return;
      }

      final sortedIds = [_loggedUserId!, scannedUserId]..sort();
      _chatId = "CHAT_${sortedIds[0]}_${sortedIds[1]}";

      print("💬 Chat ID: $_chatId");
      
      // Set up real-time message handler FIRST
      _chatApi.setMessageHandler(_handleNewMessage);
      _chatApi.setTypingHandler(_handleTyping);
      
      // Connect to WebSocket BEFORE fetching messages
      print("🔌 Connecting to WebSocket...");
      _chatApi.connectToChat(_chatId!);
      
      // Wait a bit for WebSocket connection
      await Future.delayed(const Duration(milliseconds: 500));
      
      await _fetchMessages();
      
      // Check WebSocket connection status
      if (_chatApi.isConnected) {
        print("✅ WebSocket connected successfully!");
      } else {
        print("❌ WebSocket connection failed");
      }
      
    } catch (e) {
      print("❌ Error loading token and messages: $e");
      setState(() => _isLoading = false);
    }
  }

  void _handleNewMessage(Map<String, dynamic> message) {
    if (message['chat_id'] == _chatId) {
      final messageText = message['message'] ?? "";
      final senderId = message['sender_id'];
      
      // Check if this is our own message that we already added optimistically
      final isOwnMessage = senderId == _loggedUserId;
      
      if (isOwnMessage) {
        // Find and update the optimistic message instead of adding a new one
        final existingIndex = _messages.indexWhere((msg) => 
          msg['isSending'] == true && 
          msg['text'] == messageText &&
          msg['sender_id'] == _loggedUserId
        );
        
        if (existingIndex != -1) {
          // Update the existing optimistic message
          setState(() {
            _messages[existingIndex] = {
              "sender": "me",
              "text": messageText,
              "timestamp": DateTime.parse(message['timestamp']),
              "sender_id": senderId,
              "isSending": false,
            };
          });
          print("🔄 Updated optimistic message: $messageText");
        } else {
          // If no optimistic message found, add it normally
          _addMessageToUI(message);
        }
      } else {
        // For other user's messages, just add them
        _addMessageToUI(message);
      }

      _scrollToBottom();
    }
  }

  void _addMessageToUI(Map<String, dynamic> message) {
    setState(() {
      _messages.add({
        "sender": message['sender_id'] == _loggedUserId ? "me" : "other",
        "text": message['message'] ?? "",
        "timestamp": DateTime.parse(message['timestamp']),
        "sender_id": message['sender_id'],
      });
    });
    print("📨 Added new message to UI: ${message['message']}");
  }

  void _handleTyping(String userId, bool isTyping) {
    if (userId != _loggedUserId) {
      setState(() {
        _isTyping = isTyping;
        _typingUserId = userId;
      });

      // Auto-hide typing indicator after 3 seconds
      if (isTyping) {
        _typingTimer?.cancel();
        _typingTimer = Timer(const Duration(seconds: 3), () {
          setState(() {
            _isTyping = false;
          });
        });
      }
    }
  }

  void _handleTextChange(String text) {
    // Send typing status
    if (text.isNotEmpty) {
      _chatApi.sendTypingStatus(_chatId!, _loggedUserId!, true);
      
      // Stop typing after 1 second of inactivity
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 1), () {
        _chatApi.sendTypingStatus(_chatId!, _loggedUserId!, false);
      });
    } else {
      _chatApi.sendTypingStatus(_chatId!, _loggedUserId!, false);
    }
  }

  Future<void> _fetchMessages() async {
    if (_chatId == null || _loggedUserId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      print("Fetching messages for chat: $_chatId");
      final msgs = await _chatApi.getMessages(_chatId!);
      
      setState(() {
        _messages.clear();
        _messages.addAll(msgs.map((m) {
          final senderId = m["sender_id"]?.toString() ?? "";
          final timestamp = m["timestamp"] != null
              ? DateTime.parse(m["timestamp"])
              : DateTime.now();

          return {
            "sender": senderId == _loggedUserId ? "me" : "other",
            "text": m["message"] ?? "",
            "timestamp": timestamp,
            "sender_id": senderId,
          };
        }).toList());
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      print("Error fetching messages: $e");
      setState(() => _isLoading = false);
      _showError("Failed to load messages: $e");
    }
  }

  Future<void> _sendMessage() async {
    final messageText = _controller.text.trim();
    
    if (messageText.isEmpty) return;
    if (_chatId == null || _loggedUserId == null) {
      _showError("Cannot send message - chat not initialized");
      return;
    }

    setState(() {
      _isSending = true;
    });

    // Stop typing indicator
    _chatApi.sendTypingStatus(_chatId!, _loggedUserId!, false);

    // Add message to UI immediately as "sending"
    final newMessage = {
      "sender": "me",
      "text": messageText,
      "timestamp": DateTime.now(),
      "isSending": true, // Mark as sending
      "sender_id": _loggedUserId,
    };

    setState(() {
      _messages.add(newMessage);
      _controller.clear();
    });

    _scrollToBottom();

    try {
      await _chatApi.sendMessage(
        chatId: _chatId!,
        receiverId: widget.scannedOwner['userId'],
        message: messageText,
      );
      
      // Note: We don't update the message status here anymore
      // The WebSocket response will update it via _handleNewMessage
      print("✅ Message sent to server: $messageText");
    } catch (e) {
      print("Error sending message: $e");
      _showError("Failed to send message: $e");
      
      // Remove the failed message from UI
      setState(() {
        _messages.remove(newMessage);
      });
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, bool isMe) {
    final theme = Theme.of(context);
    final isSending = message['isSending'] == true;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 20),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.grey[400]!, Colors.grey[600]!],
                ),
              ),
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 12, bottom: 4),
                      child: Text(
                        "Item Owner",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                    decoration: BoxDecoration(
                      gradient: isMe 
                          ? LinearGradient(
                              colors: [
                                theme.colorScheme.primary,
                                theme.colorScheme.primary.withOpacity(0.9),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [Colors.white, Colors.grey[50]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      borderRadius: BorderRadius.only(
                        topLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                        topRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                        bottomLeft: const Radius.circular(20),
                        bottomRight: const Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: !isMe ? Border.all(color: Colors.grey[200]!) : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message['text']!,
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.grey[800],
                            fontSize: 15,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatTime(message['timestamp']),
                              style: TextStyle(
                                color: isMe ? Colors.white70 : Colors.grey[500],
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            if (isMe && isSending) ...[
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                                ),
                              ),
                            ] else if (isMe) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.done_all, size: 12, color: Colors.white70),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withOpacity(0.8),
                  ],
                ),
              ),
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    if (!_isTyping) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.grey[400]!, Colors.grey[600]!],
              ),
            ),
            child: Icon(Icons.person, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 4),
                child: Text(
                  "Item Owner",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.grey[50]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTypingDot(0),
                    _buildTypingDot(1),
                    _buildTypingDot(2),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 600 + (index * 200)),
        curve: Curves.easeInOut,
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.grey[500],
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildQuickReplies() {
    final quickReplies = [
      "I found your item",
      "Can we coordinate pickup?",
      "Where can I return it?",
      "Please contact me at:"
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: quickReplies.map((reply) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  _controller.text = reply;
                  if (reply == "Please contact me at:") {
                    _controller.text = "Please contact me at: ";
                    _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    reply,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        titleSpacing: 0,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[100],
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Container(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.grey[400]!, Colors.grey[600]!],
                  ),
                ),
                child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.scannedOwner['ownerName'] ?? "Item Owner",
                      style: const TextStyle(
                        fontSize: 16, 
                        fontWeight: FontWeight.w600, 
                        color: Colors.black87
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _isTyping 
                          ? "typing..." 
                          : "About: ${widget.item['name'] ?? 'Unnamed Item'}",
                      style: TextStyle(
                        fontSize: 12, 
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[100],
            ),
            child: IconButton(
              icon: Icon(Icons.more_vert_rounded, color: Colors.grey[600], size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quick Replies Section
            _buildQuickReplies(),
            
            // Chat Messages
            Expanded(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Loading conversation...",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: _messages.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 64,
                                        color: Colors.grey[300],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        "Start the conversation",
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Send a message to coordinate the return",
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                                  itemCount: _messages.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index == _messages.length) {
                                      return _buildTypingIndicator();
                                    }
                                    final msg = _messages[index];
                                    final isMe = msg['sender'] == 'me';
                                    return _buildMessageBubble(msg, isMe);
                                  },
                                ),
                        ),
                      ],
                    ),
            ),
            
            // Message Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[100],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.add_rounded, color: Colors.grey[600], size: 20),
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: InputDecoration(
                                hintText: 'Type your message...',
                                hintStyle: TextStyle(color: Colors.grey[500]),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              maxLines: 3,
                              minLines: 1,
                              onChanged: _handleTextChange,
                              onSubmitted: (_) => _sendMessage(),
                              style: TextStyle(
                                color: Colors.grey[800],
                                fontSize: 15,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.emoji_emotions_outlined, color: Colors.grey[500], size: 22),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: _isSending
                        ? Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                            onPressed: _sendMessage,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
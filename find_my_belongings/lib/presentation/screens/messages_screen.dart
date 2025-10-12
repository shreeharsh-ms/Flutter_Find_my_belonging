import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/logger.dart';
import 'chat_screen.dart';
import '../../data/services/messages_api.dart';
import '../widgets/custom_bottom_nav.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final MessagesApi _messagesApi = MessagesApi();
  final List<Map<String, dynamic>> _conversations = [];
  bool _isLoading = true;
  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserEmail;
  int _currentNavIndex = 2; // Messages is at index 2

  @override
  void initState() {
    super.initState();
    _loadUserDataAndChats();
  }

  Future<void> _loadUserDataAndChats() async {
    try {
      // Load user data from SharedPreferences - FIXED KEYS
      final prefs = await SharedPreferences.getInstance();
      _currentUserId = prefs.getString('userId'); // Fixed: 'userId' not 'user_id'
      _currentUserName = prefs.getString('userName') ?? 'Unknown';
      _currentUserEmail = prefs.getString('userEmail') ?? 'Unknown';

      // Debug: Print all stored data
      print("Stored userId: $_currentUserId");
      print("Stored userName: $_currentUserName");
      print("Stored userEmail: $_currentUserEmail");
      print("All SharedPreferences keys: ${prefs.getKeys()}");

      if (_currentUserId == null) {
        AppLogger.w('No user ID found in storage', tag: 'MessagesScreen');
        setState(() => _isLoading = false);
        return;
      }

      // Load token and fetch chats from API
      await _messagesApi.loadToken();
      final chats = await _messagesApi.getChats();
      
      print("Fetched ${chats.length} chats from API");
      
      // Transform API response to conversation format
      final conversations = await _transformChatsToConversations(chats);
      
      setState(() {
        _conversations.clear();
        _conversations.addAll(conversations);
        _isLoading = false;
      });
      
    } catch (e) {
      AppLogger.e('Error loading chats: $e', tag: 'MessagesScreen');
      setState(() => _isLoading = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load messages: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> _transformChatsToConversations(
      List<Map<String, dynamic>> chats) async {
    final List<Map<String, dynamic>> conversations = [];

    for (final chat in chats) {
      try {
        // Determine the other user in the conversation
        final otherUserId = chat['sender_id'] == _currentUserId 
            ? chat['receiver_id'] 
            : chat['sender_id'];
        
        // Get user info for the other user from API
        final otherUserInfo = await _getUserInfoFromApi(otherUserId);
        
        conversations.add({
          'chat_id': chat['chat_id'],
          'userName': otherUserInfo['ownerName'] ?? 'Unknown User',
          'lastMessage': chat['last_message'] ?? 'No messages yet',
          'time': _formatTimestamp(chat['timestamp']),
          'unread': false,
          'itemName': 'Found Item', // You can customize this
          'userId': otherUserId,
          'userEmail': otherUserInfo['ownerEmail'] ?? 'Unknown',
        });
      } catch (e) {
        AppLogger.e('Error processing chat ${chat['chat_id']}: $e', tag: 'MessagesScreen');
        // Add a fallback conversation entry
        conversations.add({
          'chat_id': chat['chat_id'],
          'userName': 'Unknown User',
          'lastMessage': chat['last_message'] ?? 'No messages yet',
          'time': _formatTimestamp(chat['timestamp']),
          'unread': false,
          'itemName': 'Found Item',
          'userId': chat['sender_id'] == _currentUserId ? chat['receiver_id'] : chat['sender_id'],
          'userEmail': 'unknown@example.com',
        });
      }
    }

    return conversations;
  }

  Future<Map<String, dynamic>> _getUserInfoFromApi(String userId) async {
    try {
      final response = await _messagesApi.getUserInfo(userId);
      return response;
    } catch (e) {
      AppLogger.e('Error fetching user info for $userId: $e', tag: 'MessagesScreen');
      return {
        'ownerName': _extractNameFromUserId(userId),
        'ownerEmail': 'unknown@example.com',
      };
    }
  }

  String _extractNameFromUserId(String userId) {
    if (userId.startsWith('FMB_USER_')) {
      final suffix = userId.replaceFirst('FMB_USER_', '');
      return 'User ${suffix.toUpperCase()}';
    }
    return 'Unknown User';
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Just now';
    
    try {
      final dateTime = DateTime.parse(timestamp.toString());
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      
      if (difference.inMinutes < 1) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
      if (difference.inHours < 24) return '${difference.inHours}h ago';
      if (difference.inDays < 7) return '${difference.inDays}d ago';
      
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return 'Unknown time';
    }
  }

  void _handleConversationTap(Map<String, dynamic> conversation) {
    AppLogger.i('Conversation tapped: ${conversation['chat_id']}', tag: 'MessagesScreen');
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          item: {
            'name': conversation['itemName'],
          },
          scannedOwner: {
            'ownerName': conversation['userName'],
            'ownerEmail': conversation['userEmail'],
            'userId': conversation['userId'],
          },
          loggedUser: {
            'userName': _currentUserName ?? 'Me',
            'userEmail': _currentUserEmail ?? 'Unknown',
            'userId': _currentUserId ?? 'unknown_user',
          },
        ),
      ),
    );
  }

void _onNavItemTapped(int index) {
  if (index == _currentNavIndex) return; // Already on current screen
  
  switch (index) {
    case 0: // Dashboard
      Navigator.pushNamedAndRemoveUntil(
        context, 
        '/dashboard', 
        (route) => false
      );
      break;
    case 1: // Lost & Found
      Navigator.pushNamedAndRemoveUntil(
        context, 
        '/lost-found', 
        (route) => false
      );
      break;
    case 2: // Messages - already here, so do nothing
      break;
    case 3: // Settings
      Navigator.pushNamedAndRemoveUntil(
        context, 
        '/settings', 
        (route) => false
      );
      break;
  }

  setState(() {
    _currentNavIndex = index; // Update the tracker
  });
}

  void _goToHome() {
    Navigator.pushNamedAndRemoveUntil(
      context, 
      '/dashboard', 
      (route) => false
    );
  }

  Future<void> _refreshChats() async {
    setState(() => _isLoading = true);
    await _loadUserDataAndChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goToHome, // Now goes to home page instead of just back
          tooltip: 'Back to Home',
        ),
        title: const Text('Messages'),
        actions: [
          IconButton(
            onPressed: _refreshChats,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Main content area
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _conversations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No conversations yet',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start a conversation by scanning a QR code',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshChats,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _conversations.length,
                          itemBuilder: (context, index) {
                            final conversation = _conversations[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  child: Text(
                                    conversation['userName'][0],
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        conversation['userName'],
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (conversation['unread']) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: Colors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      conversation['lastMessage'],
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      conversation['itemName'],
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Text(
                                  conversation['time'],
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                onTap: () => _handleConversationTap(conversation),
                              ),
                            );
                          },
                        ),
                      ),
          ),
          
          // Bottom Navigation - placed at the bottom, not overlapping content
          CustomBottomNav(
            currentIndex: _currentNavIndex,
            onTap: _onNavItemTapped,
          ),
        ],
      ),
    );
  }
}
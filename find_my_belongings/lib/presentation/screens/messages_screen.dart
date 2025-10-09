// lib/presentation/screens/messages_screen.dart
import 'package:flutter/material.dart';
import '../../core/logger.dart';
import 'package:find_my_belongings/presentation/screens/chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<Map<String, dynamic>> _conversations = [
    {
      'id': '1',
      'userName': 'Rahul Sharma',
      'lastMessage': 'I found your water bottle near the sports complex',
      'time': '5 min ago',
      'unread': true,
      'itemName': 'Water Bottle',
    },
    {
      'id': '2',
      'userName': 'Priya Patel',
      'lastMessage': 'Is this your physics textbook?',
      'time': '1 hr ago',
      'unread': false,
      'itemName': 'Physics Textbook',
    },
    {
      'id': '3',
      'userName': 'Amit Kumar',
      'lastMessage': 'I think I saw your bag in the library',
      'time': '2 hrs ago',
      'unread': false,
      'itemName': 'Black Backpack',
    },
  ];

  void _handleConversationTap(Map<String, dynamic> conversation) {
    AppLogger.i('Conversation tapped: ${conversation['id']}', tag: 'MessagesScreen');
    // Navigate to chat screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
        item: {'name': conversation['itemName']},
        otherUser: {
            'name': conversation['userName'],
            'contact': '${conversation['userName'].toLowerCase().replaceAll(' ', '')}@college.edu',
        },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            onPressed: () {
              AppLogger.i('Search messages tapped', tag: 'MessagesScreen');
            },
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: _conversations.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No messages yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _conversations.length,
              itemBuilder: (context, index) {
                final conversation = _conversations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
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
                        Text(
                          conversation['userName'],
                          style: const TextStyle(fontWeight: FontWeight.w600),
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
                        Text(conversation['lastMessage']),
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
    );
  }
}
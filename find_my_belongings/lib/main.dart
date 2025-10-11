// lib/main.dart
import 'package:flutter/material.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/signup_screen.dart';
import 'presentation/screens/qr_scanner_screen.dart';
import 'presentation/screens/dashboard_screen.dart' as dashboard;
import 'presentation/screens/qr_generator_screen.dart' as qr;
 
import 'presentation/screens/lost_found_screen.dart';
import 'presentation/screens/report_lost_item_screen.dart';
import 'presentation/screens/item_detail_screen.dart';
import 'package:find_my_belongings/presentation/screens/chat_screen.dart';
import 'presentation/screens/messages_screen.dart';
import 'presentation/screens/what_did_you_find_screen.dart';
import 'presentation/screens/found_item_report_screen.dart'; // Import new screen
import 'presentation/routes/app_routes.dart';
import 'core/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/screens/dashboard_screen.dart' as dashboard;
import 'presentation/screens/found_item_detail_screen.dart'; 


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Find My Belongings',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ScreenSelector(),
      routes: {
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.dashboard: (context) => const dashboard.DashboardScreen(),
        AppRoutes.qrGenerator: (context) => const qr.QRGeneratorScreen(),
        AppRoutes.settings: (context) => const SettingsScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.signup: (context) => const SignupScreen(),
        AppRoutes.qrScanner: (context) => const QRScannerScreen(),
        AppRoutes.lostFound: (context) => const LostFoundScreen(),
        AppRoutes.reportLostItem: (context) => const ReportLostItemScreen(),
        AppRoutes.itemDetail: (context) => const ItemDetailScreen(item: {}),
        AppRoutes.messages: (context) => const MessagesScreen(),
        
        // Route with arguments
        AppRoutes.chat: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
          return ChatScreen(
            item: args['item'] ?? {},
            scannedOwner: args['scannedOwner'] ?? {},
            loggedUser: args['loggedUser'] ?? {},
          );
        },
        
        AppRoutes.whatDidYouFind: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
          return WhatDidYouFindScreen(
            scannedOwner: args['scannedOwner'] ?? {},
            loggedUser: args['loggedUser'] ?? {},
          );
        },
        // In your main.dart routes section
AppRoutes.foundItemDetail: (context) {
  final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
  return FoundItemDetailScreen(
    report: args['report'] ?? {},
    onStatusUpdate: args['onStatusUpdate'] ?? () {},
  );
},
        // New Found Item Report route
// In main.dart routes section
AppRoutes.foundItemReport: (context) {
  final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
  return FoundItemReportScreen(
    itemDetails: args['itemDetails'] ?? {},
    userInfo: args['userInfo'] ?? {},
  );
},
      },
    );
  }
}

class ScreenSelector extends StatefulWidget {
  const ScreenSelector({super.key});

  @override
  State<ScreenSelector> createState() => _ScreenSelectorState();
}

class _ScreenSelectorState extends State<ScreenSelector> {
  Map<String, dynamic> loggedUser = {};
  Map<String, dynamic> scannedOwner = {}; // You can populate this if needed

  @override
  void initState() {
    super.initState();
    _loadLoggedUser();
  }

  Future<void> _loadLoggedUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {  
      loggedUser = {
        'userName': prefs.getString('userName') ?? 'Unknown',
        'userEmail': prefs.getString('userEmail') ?? 'Unknown',
        'userId': prefs.getString('userId') ?? 'unknown_user_${DateTime.now().millisecondsSinceEpoch}',
        'department': prefs.getString('userDepartment') ?? 'Unknown Department',
        'phone': prefs.getString('phone') ?? '',
      };
    });

    AppLogger.i('Loaded loggedUser: $loggedUser', tag: 'ScreenSelector');
  }

  @override
  Widget build(BuildContext context) {
    final screens = {
      'Dashboard': AppRoutes.dashboard,
      'Lost & Found': AppRoutes.lostFound,
      'What Did You Find': AppRoutes.whatDidYouFind,
      'Found Item Report': AppRoutes.foundItemReport,
      'Home Screen': AppRoutes.home,
      'Settings': AppRoutes.settings,
      'Login': AppRoutes.login,
      'Signup': AppRoutes.signup,
      'QR Generator': AppRoutes.qrGenerator,
      'QR Scanner': AppRoutes.qrScanner,
      'Messages': AppRoutes.messages,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find My Belongings - Screen Selector'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Info Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 40,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Find My Belongings',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepPurple,
                                    ),
                              ),
                              Text(
                                'Track and recover your lost items with QR codes',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Development Mode - Screen Navigator',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Available Screens:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: screens.entries.map((entry) {
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: _getScreenIcon(entry.key),
                      title: Text(
                        entry.key,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () {
                        AppLogger.i('Navigating to ${entry.key}',
                            tag: 'ScreenSelector');

                        // Screens that require user/scanned owner info
                        if (entry.key == 'Found Item Report') {
                          Navigator.pushNamed(
                            context,
                            entry.value,
                            arguments: {
                              'itemDetails': {
                                'id': 'demo_item_123',
                                'name': 'iPhone 13 Pro',
                                'category': 'Electronics',
                                'description': 'Found near library',
                              },
                              'userInfo': loggedUser,
                              'itemOwnerInfo': scannedOwner,
                            },
                          );
                        } else if (entry.key == 'What Did You Find') {
                          Navigator.pushNamed(
                            context,
                            entry.value,
                            arguments: {
                              'loggedUser': loggedUser,
                              'scannedOwner': scannedOwner,
                            },
                          );
                        } else {
                          Navigator.pushNamed(context, entry.value);
                        }
                      },
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getScreenIcon(String screenName) {
    switch (screenName) {
      case 'Dashboard':
        return const Icon(Icons.dashboard_rounded, color: Colors.deepPurple);
      case 'Lost & Found':
        return const Icon(Icons.search_rounded, color: Colors.orange);
      case 'What Did You Find':
        return const Icon(Icons.find_in_page_rounded, color: Colors.blue);
      case 'Found Item Report':
        return const Icon(Icons.report_rounded, color: Colors.green);
      case 'Home Screen':
        return const Icon(Icons.home_rounded, color: Colors.blue);
      case 'Settings':
        return const Icon(Icons.settings_rounded, color: Colors.grey);
      case 'Login':
        return const Icon(Icons.login_rounded, color: Colors.green);
      case 'Signup':
        return const Icon(Icons.person_add_rounded, color: Colors.orange);
      case 'QR Generator':
        return const Icon(Icons.qr_code_2_rounded, color: Colors.purple);
      case 'QR Scanner':
        return const Icon(Icons.qr_code_scanner_rounded, color: Colors.teal);
      case 'Messages':
        return const Icon(Icons.chat_rounded, color: Colors.pink);
      default:
        return const Icon(Icons.device_unknown_rounded, color: Colors.grey);
    }
  }
}
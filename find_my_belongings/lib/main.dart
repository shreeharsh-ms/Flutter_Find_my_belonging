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
import 'presentation/screens/found_item_report_screen.dart';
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
      home: const AuthWrapper(),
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
        
        AppRoutes.foundItemDetail: (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? {};
          return FoundItemDetailScreen(
            report: args['report'] ?? {},
            onStatusUpdate: args['onStatusUpdate'] ?? () {},
          );
        },
        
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

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userEmail = prefs.getString('userEmail');
    final String? userId = prefs.getString('userId');
    
    setState(() {
      _isLoggedIn = (userEmail != null && userId != null);
      _isLoading = false;
    });

    AppLogger.i('User login status: $_isLoggedIn', tag: 'AuthWrapper');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text(
                'Loading...',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    // If user is logged in, show dashboard, otherwise show login screen
    return _isLoggedIn ? const dashboard.DashboardScreen() : const LoginScreen();
  }
}
// lib/presentation/routes/app_routes.dart
class AppRoutes {
  // Splash / Launch
  static const splash = '/';
  
  // Authentication
  static const login = '/login';
  static const signup = '/signup';
  
  // Main App Screens
  static const home = '/home';
  static const dashboard = '/dashboard';
  static const settings = '/settings';
  
  // QR Code Screens
  static const qrGenerator = '/qr-generator';
  static const qrScanner = '/qr-scanner';

  // Profile / Account
  static const profile = '/profile';

  // Lost & Found Screens
  static const lostFound = '/lost-found';
  static const lostItems = '/lost-items';
  static const reportLostItem = '/report-lost-item';
  static const itemDetail = '/item-detail';
  static const whatDidYouFind = '/what-did-you-find';
  static const foundItemReport = '/found-item-report'; // Added new route

  // Messages / Communication
  static const messages = '/messages';
  static const chat = '/chat';
  static const String foundItemDetail = '/found-item-detail';
}
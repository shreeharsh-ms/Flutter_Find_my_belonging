import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://0.0.0.0:8000';

  static Future<void> storeUserProfileData(Map<String, dynamic> userData) async {
  try {
    final prefs = await SharedPreferences.getInstance();

    // Store phone number
    if (userData['phone'] != null && userData['phone'].toString().isNotEmpty) {
      await prefs.setString('userPhone', userData['phone'].toString());
      print("✅ Stored phone: ${userData['phone']}");
    }

    // Store student ID
    if (userData['student_id'] != null && userData['student_id'].toString().isNotEmpty) {
      await prefs.setString('studentId', userData['student_id'].toString());
      print("✅ Stored student ID: ${userData['student_id']}");
    }

    // Store address
    if (userData['address'] != null && userData['address'].toString().isNotEmpty) {
      await prefs.setString('userAddress', userData['address'].toString());
      print("✅ Stored address: ${userData['address']}");
    }

    print('✅ Successfully stored additional user profile data');
  } catch (e) {
    print('❌ Error storing user profile data: $e');
  }
}

static Future<Map<String, dynamic>> getUserProfileData() async {
  final prefs = await SharedPreferences.getInstance();
  return {
    'fullName': prefs.getString('userName') ?? 'Unknown',
    'contactNumber': prefs.getString('userPhone') ?? 'Not provided',
    'email': prefs.getString('userEmail') ?? 'Unknown',
    'studentId': prefs.getString('studentId') ?? 'Not provided',
    'address': prefs.getString('userAddress') ?? 'Not provided',
    'department': prefs.getString('userDepartment') ?? 'General',
  };
}

  /// Login API with proper user data caching
static Future<Map<String, dynamic>> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
  try {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("Login response data: $data");

      // Store all user data locally
      final prefs = await SharedPreferences.getInstance();
      
      // Store basic user info
      await prefs.setString('token', data['token']);
      await prefs.setString('userId', data['userId']?.toString() ?? '');
      await prefs.setString('userName', data['full_name']?.toString() ?? email.split('@')[0]);
      await prefs.setString('userEmail', email);
      await prefs.setString('userDepartment', data['department']?.toString() ?? 'General');
      if (data['student_id'] != null) {
  await prefs.setString('studentId', data['student_id'].toString());
}

      if (data['qr_code'] != null) {
        await prefs.setString('user_qr', data['qr_code']);
      }
            if (data['phone'] != null) {
        await prefs.setString('userPhone', data['phone'].toString());
      }

      if (data['address'] != null) {
        await prefs.setString('userAddress', data['address'].toString());
      }
      // ✅ CRITICAL: Fetch ACTUAL settings from backend API
      try {
        await fetchUserSettingsFromAPI();
        print("✅ Successfully fetched settings from API");
      } catch (e) {
        print("⚠️ Could not fetch settings from API, using login response: $e");
        // Fallback to storing whatever came in login response
        await _storePrivacySettings(data, prefs);
        await _storeNotificationSettings(data, prefs);
      }

      // Debug: Print all stored data
      await debugStoredData();
  print("🔹 Login Debug — Stored Values Immediately After Login:");
print("Token: ${prefs.getString('token')}");
print("User ID: ${prefs.getString('userId')}");
print("Student ID: ${prefs.getString('studentId')}");
print("Full Name: ${prefs.getString('userName')}");
print("Email: ${prefs.getString('userEmail')}");
print("Phone: ${prefs.getString('userPhone')}");
print("Department: ${prefs.getString('userDepartment')}");
print("QR Code Exists?: ${prefs.getString('user_qr') != null}");
print("Privacy - qr_code_visibility: ${prefs.getBool('qr_code_visibility')}");
print("Privacy - profile_visibility: ${prefs.getString('profile_visibility')}");
print("Privacy - two_factor_auth: ${prefs.getBool('two_factor_auth')}");
print("Notifications - push_notifications: ${prefs.getBool('push_notifications')}");
print("Notifications - found_item_alerts: ${prefs.getBool('found_item_alerts')}");
print("Notifications - message_notifications: ${prefs.getBool('message_notifications')}");
print("Notifications - scan_notifications: ${prefs.getBool('scan_notifications')}");
print("Notifications - sound_vibration: ${prefs.getBool('sound_vibration')}");

      return {'success': true, 'data': data};
    } else {
      final error = jsonDecode(response.body);
      return {
        'success': false,
        'message': error['msg'] ?? 'Invalid credentials',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'message': 'An error occurred: $e',
    };
  }
}
static Future<void> _storePrivacySettings(Map<String, dynamic> data, SharedPreferences prefs) async {
  try {
    // REMOVE the hardcoded defaults - use the actual API data!
    bool qrVisible = true; // Default to true, not false
    String profileVis = 'only_known_users';
    bool twoFA = false;

    if (data.containsKey('privacy') && data['privacy'] is Map) {
      final privacy = data['privacy'] as Map<String, dynamic>;

      // Use the actual values from API, don't default to false
      qrVisible = privacy['qr_code_visibility'] == true;
      profileVis = privacy['profile_visibility']?.toString() ?? 'only_known_users';
      twoFA = privacy['two_factor_auth'] == true;
      
      print("🔍 [ApiService] Privacy data from API:");
      print("🔍 [ApiService] qr_code_visibility: ${privacy['qr_code_visibility']}");
      print("🔍 [ApiService] profile_visibility: ${privacy['profile_visibility']}");
      print("🔍 [ApiService] two_factor_auth: ${privacy['two_factor_auth']}");
    } else {
      print("⚠️ [ApiService] No privacy data in API response, using defaults");
    }

    await prefs.setBool('qr_code_visibility', qrVisible);
    await prefs.setString('profile_visibility', profileVis);
    await prefs.setBool('two_factor_auth', twoFA);

    print("✅ [ApiService] Stored privacy settings:");
    print("✅ [ApiService] qr_code_visibility: $qrVisible");
    print("✅ [ApiService] profile_visibility: $profileVis");
    print("✅ [ApiService] two_factor_auth: $twoFA");
  } catch (e) {
    print("❌ [ApiService] Error storing privacy settings: $e");
  }
}
  /// NEW: Store notification settings
  static Future<void> _storeNotificationSettings(Map<String, dynamic> data, SharedPreferences prefs) async {
    try {
      // Check if notifications data exists in the response
      if (data.containsKey('notifications') && data['notifications'] is Map) {
        final notifications = data['notifications'] as Map<String, dynamic>;
        
        // Store push notifications
        if (notifications.containsKey('push_notifications')) {
          await prefs.setBool('push_notifications', notifications['push_notifications'] == true);
          print("Stored push_notifications: ${notifications['push_notifications']}");
        } else {
          await prefs.setBool('push_notifications', true); // default
          print("Stored default push_notifications: true");
        }
        
        // Store found item alerts
        if (notifications.containsKey('found_item_alerts')) {
          await prefs.setBool('found_item_alerts', notifications['found_item_alerts'] == true);
          print("Stored found_item_alerts: ${notifications['found_item_alerts']}");
        } else {
          await prefs.setBool('found_item_alerts', true); // default
          print("Stored default found_item_alerts: true");
        }
        
        // Store message notifications
        if (notifications.containsKey('message_notifications')) {
          await prefs.setBool('message_notifications', notifications['message_notifications'] == true);
          print("Stored message_notifications: ${notifications['message_notifications']}");
        } else {
          await prefs.setBool('message_notifications', true); // default
          print("Stored default message_notifications: true");
        }
        
        // Store scan notifications
        if (notifications.containsKey('scan_notifications')) {
          await prefs.setBool('scan_notifications', notifications['scan_notifications'] == true);
          print("Stored scan_notifications: ${notifications['scan_notifications']}");
        } else {
          await prefs.setBool('scan_notifications', false); // default
          print("Stored default scan_notifications: false");
        }
        
        // Store sound vibration
        if (notifications.containsKey('sound_vibration')) {
          await prefs.setBool('sound_vibration', notifications['sound_vibration'] == true);
          print("Stored sound_vibration: ${notifications['sound_vibration']}");
        } else {
          await prefs.setBool('sound_vibration', true); // default
          print("Stored default sound_vibration: true");
        }
      } else {
        // Set default notification settings if not provided
        await prefs.setBool('push_notifications', true);
        await prefs.setBool('found_item_alerts', true);
        await prefs.setBool('message_notifications', true);
        await prefs.setBool('scan_notifications', false);
        await prefs.setBool('sound_vibration', true);
        print("Stored default notification settings");
      }
    } catch (e) {
      print("Error storing notification settings: $e");
    }
  }

  /// Fetch dashboard API
/// Fetch dashboard API
static Future<Map<String, dynamic>> fetchDashboard(String token) async {
  try {
    final url = Uri.parse('$baseUrl/dashboard');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Update department from dashboard if available
      if (data.containsKey('department') && data['department'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userDepartment', data['department'].toString());
        print("Updated userDepartment from dashboard: ${data['department'].toString()}");
      }

      // ✅ CRITICAL: Fetch ACTUAL settings from API, not just use dashboard data
      try {
        await fetchUserSettingsFromAPI();
      } catch (e) {
        print("⚠️ Could not fetch settings in dashboard: $e");
        // Fallback
        final prefs = await SharedPreferences.getInstance();
        await _storePrivacySettings(data, prefs);
        await _storeNotificationSettings(data, prefs);
      }

      return {'success': true, 'data': data};
    } else if (response.statusCode == 401) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      return {'success': false, 'message': 'Unauthorized. Please log in again.'};
    } else {
      return {'success': false, 'message': 'Failed to load dashboard'};
    }
  } catch (e) {
    return {'success': false, 'message': 'Error: $e'};
  }
}
  /// Debug method to check stored data
  static Future<void> debugStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    print("=== DEBUG: Stored SharedPreferences ===");
    print("token: ${prefs.getString('token')}");
    print("userId: ${prefs.getString('userId')}");
    print("userName: ${prefs.getString('userName')}");
    print("userEmail: ${prefs.getString('userEmail')}");
    print("userDepartment: ${prefs.getString('userDepartment')}");
    print("user_qr: ${prefs.getString('user_qr') != null ? 'Exists' : 'NULL'}");
    
    // NEW: Print privacy settings
    print("--- Privacy Settings ---");
    print("qr_code_visibility: ${prefs.getBool('qr_code_visibility')}");
    print("profile_visibility: ${prefs.getString('profile_visibility')}");
    print("two_factor_auth: ${prefs.getBool('two_factor_auth')}");
    
    // NEW: Print notification settings
    print("--- Notification Settings ---");
    print("push_notifications: ${prefs.getBool('push_notifications')}");
    print("found_item_alerts: ${prefs.getBool('found_item_alerts')}");
    print("message_notifications: ${prefs.getBool('message_notifications')}");
    print("scan_notifications: ${prefs.getBool('scan_notifications')}");
    print("sound_vibration: ${prefs.getBool('sound_vibration')}");
    
    print("All keys: ${prefs.getKeys()}");
    print("======================================");
  }

  /// NEW: Method to update privacy settings
  static Future<void> updatePrivacySettings({
    required bool qrCodeVisibility,
    required String profileVisibility,
    required bool twoFactorAuth,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('qr_code_visibility', qrCodeVisibility);
    await prefs.setString('profile_visibility', profileVisibility);
    await prefs.setBool('two_factor_auth', twoFactorAuth);
    print("Updated privacy settings:");
    print("  qr_code_visibility: $qrCodeVisibility");
    print("  profile_visibility: $profileVisibility");
    print("  two_factor_auth: $twoFactorAuth");
  }

  /// NEW: Method to update notification settings
  static Future<void> updateNotificationSettings({
    required bool pushNotifications,
    required bool foundItemAlerts,
    required bool messageNotifications,
    required bool scanNotifications,
    required bool soundVibration,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('push_notifications', pushNotifications);
    await prefs.setBool('found_item_alerts', foundItemAlerts);
    await prefs.setBool('message_notifications', messageNotifications);
    await prefs.setBool('scan_notifications', scanNotifications);
    await prefs.setBool('sound_vibration', soundVibration);
    print("Updated notification settings:");
    print("  push_notifications: $pushNotifications");
    print("  found_item_alerts: $foundItemAlerts");
    print("  message_notifications: $messageNotifications");
    print("  scan_notifications: $scanNotifications");
    print("  sound_vibration: $soundVibration");
  }

  /// NEW: Method to get privacy settings
/// ALWAYS fetch from API, don't use local cache for settings
/// NEW: Actually fetch settings from backend API
static Future<Map<String, dynamic>> fetchUserSettingsFromAPI() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final url = Uri.parse('$baseUrl/user/settings');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("✅ [ApiService] ACTUAL API Response: $data");
      
      // Store the ACTUAL API response in SharedPreferences
      await _storePrivacySettings(data, prefs);
      await _storeNotificationSettings(data, prefs);
      
      return data;
    } else {
      throw Exception('Failed to fetch settings from API');
    }
  } catch (e) {
    print("❌ [ApiService] Error fetching settings from API: $e");
    rethrow;
  }
}
static Future<Map<String, dynamic>> getPrivacySettings() async {
  try {
    // First, try to fetch from API
    final apiSettings = await fetchUserSettingsFromAPI();
    
    if (apiSettings.containsKey('privacy')) {
      final privacy = apiSettings['privacy'] as Map<String, dynamic>;
      print("✅ [ApiService] Privacy settings from API: $privacy");
      return {
        'qr_code_visibility': privacy['qr_code_visibility'] ?? true,
        'profile_visibility': privacy['profile_visibility'] ?? 'only_known_users',
        'two_factor_auth': privacy['two_factor_auth'] ?? false,
      };
    }
    
    // Fallback to local cache only if API fails
    final prefs = await SharedPreferences.getInstance();
    return {
      'qr_code_visibility': prefs.getBool('qr_code_visibility') ?? true,
      'profile_visibility': prefs.getString('profile_visibility') ?? 'only_known_users',
      'two_factor_auth': prefs.getBool('two_factor_auth') ?? false,
    };
  } catch (e) {
    print("❌ [ApiService] Error getting privacy settings: $e");
    // Final fallback
    final prefs = await SharedPreferences.getInstance();
    return {
      'qr_code_visibility': prefs.getBool('qr_code_visibility') ?? true,
      'profile_visibility': prefs.getString('profile_visibility') ?? 'only_known_users',
      'two_factor_auth': prefs.getBool('two_factor_auth') ?? false,
    };
  }
}

  /// NEW: Method to get notification settings
  static Future<Map<String, dynamic>> getNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'push_notifications': prefs.getBool('push_notifications') ?? true,
      'found_item_alerts': prefs.getBool('found_item_alerts') ?? true,
      'message_notifications': prefs.getBool('message_notifications') ?? true,
      'scan_notifications': prefs.getBool('scan_notifications') ?? false,
      'sound_vibration': prefs.getBool('sound_vibration') ?? true,
    };
  }

  /// Method to update user department
  static Future<void> updateUserDepartment(String department) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userDepartment', department);
    print("Updated userDepartment: $department");
  }

  /// Method to get user department
  static Future<String?> getUserDepartment() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userDepartment');
  }
}
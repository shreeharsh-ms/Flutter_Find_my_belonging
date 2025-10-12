// lib/data/services/settings_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/logger.dart';

class SettingsApi {
  static const String baseUrl = 'http://0.0.0.0:8000'; // Your Flask backend URL
  
  // Load JWT token from shared preferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Update user profile
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String phone,
    required String department,
    required String organization,
    required String address,
    String? profileImage,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'full_name': fullName,
          'phone': phone,
          'department': department,
          'organization': organization,
          'address': address,
          'profile_image': profileImage,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Profile updated successfully', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to update profile');
      }
    } catch (e) {
      AppLogger.e('Error updating profile: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Change password
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Password changed successfully', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to change password');
      }
    } catch (e) {
      AppLogger.e('Error changing password: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Update notification preferences
  Future<Map<String, dynamic>> updateNotificationPreferences({
    required bool pushNotifications,
    required bool foundItemAlerts,
    required bool messageNotifications,
    required bool scanNotifications,
    required bool soundVibration,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'push_notifications': pushNotifications,
          'found_item_alerts': foundItemAlerts,
          'message_notifications': messageNotifications,
          'scan_notifications': scanNotifications,
          'sound_vibration': soundVibration,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Notification preferences updated', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to update notifications');
      }
    } catch (e) {
      AppLogger.e('Error updating notifications: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Update privacy settings
  Future<Map<String, dynamic>> updatePrivacySettings({
    required bool qrCodeVisibility,
    required String profileVisibility,
    required bool twoFactorAuth,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/privacy'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'qr_code_visibility': qrCodeVisibility,
          'profile_visibility': profileVisibility,
          'two_factor_auth': twoFactorAuth,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Privacy settings updated', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to update privacy settings');
      }
    } catch (e) {
      AppLogger.e('Error updating privacy settings: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Update app preferences
  Future<Map<String, dynamic>> updateAppPreferences({
    required String theme,
    required String language,
    required bool autoLogin,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user/preferences'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'theme': theme,
          'language': language,
          'auto_login': autoLogin,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('App preferences updated', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to update app preferences');
      }
    } catch (e) {
      AppLogger.e('Error updating app preferences: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Clear cache (local operation)
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Clear cached data but keep user credentials
      final String? token = prefs.getString('token');
      final String? userId = prefs.getString('userId');
      final String? userName = prefs.getString('userName');
      final String? userEmail = prefs.getString('userEmail');
      
      await prefs.clear();
      
      // Restore user credentials
      if (token != null) await prefs.setString('token', token);
      if (userId != null) await prefs.setString('userId', userId);
      if (userName != null) await prefs.setString('userName', userName);
      if (userEmail != null) await prefs.setString('userEmail', userEmail);
      
      AppLogger.i('Cache cleared successfully', tag: 'SettingsApi');
    } catch (e) {
      AppLogger.e('Error clearing cache: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Download user data
  Future<Map<String, dynamic>> downloadUserData() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user/export-data'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('User data export initiated', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to download user data');
      }
    } catch (e) {
      AppLogger.e('Error downloading user data: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Delete user account
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/user/account'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Account deletion initiated', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to delete account');
      }
    } catch (e) {
      AppLogger.e('Error deleting account: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Get user settings
  Future<Map<String, dynamic>> getUserSettings() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user/settings'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('User settings loaded', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to load user settings');
      }
    } catch (e) {
      AppLogger.e('Error loading user settings: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Link social account
  Future<Map<String, dynamic>> linkSocialAccount({
    required String provider,
    required String token,
  }) async {
    try {
      final authToken = await _getToken();
      if (authToken == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/user/link-account'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode({
          'provider': provider,
          'provider_token': token,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Social account linked: $provider', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to link account');
      }
    } catch (e) {
      AppLogger.e('Error linking social account: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Unlink social account
  Future<Map<String, dynamic>> unlinkSocialAccount(String provider) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/user/unlink-account'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'provider': provider,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Social account unlinked: $provider', tag: 'SettingsApi');
        return data;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to unlink account');
      }
    } catch (e) {
      AppLogger.e('Error unlinking social account: $e', tag: 'SettingsApi');
      rethrow;
    }
  }

  // Get linked accounts
  Future<List<dynamic>> getLinkedAccounts() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('User not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user/linked-accounts'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        AppLogger.i('Linked accounts loaded', tag: 'SettingsApi');
        return data['linked_accounts'] ?? [];
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['msg'] ?? 'Failed to load linked accounts');
      }
    } catch (e) {
      AppLogger.e('Error loading linked accounts: $e', tag: 'SettingsApi');
      rethrow;
    }
  }
}
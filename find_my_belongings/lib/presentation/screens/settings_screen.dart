// lib/presentation/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/logger.dart';
import '../widgets/custom_bottom_nav.dart';
import '../../core/theme/settings_color_theme.dart' as theme;
import '../../data/services/settings_api.dart';
import '../../data/services/api_service.dart'; // Import the ApiService

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _currentNavIndex = 3; // Settings is at index 3
  final SettingsApi _settingsApi = SettingsApi();
  
  // Account Settings
  String _userName = 'John Doe';
  String _userEmail = 'john.doe@example.com';
  String _userPhone = '+1 (555) 123-4567';
  String _userDepartment = 'Engineering';
  
  // Notification Settings - Initialize as null to show loading
  bool? _pushNotifications;
  bool? _foundItemAlerts;
  bool? _messageNotifications;
  bool? _scanNotifications;
  bool? _soundVibration;
  
  // Privacy & Security - Initialize as null to show loading
  bool? _qrCodeVisibility;
  bool? _twoFactorAuth;
  
  // Data & Storage
  String _cacheSize = '24.5 MB';
  bool _isLoading = false;
  bool _updatingSettings = false;
  bool _settingsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUserSettings();
  }
  
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Unknown User';
      _userEmail = prefs.getString('userEmail') ?? 'Unknown Email';
      _userPhone = prefs.getString('phone') ?? 'Not provided';
      _userDepartment = prefs.getString('userDepartment') ?? 'Unknown Department';
    });
  }

Future<void> _loadUserSettings() async {
  try {
    setState(() {
      _isLoading = true;
      _settingsLoaded = false;
    });

    AppLogger.i('🔍 [SettingsScreen] Starting to load user settings...', tag: 'SettingsScreen');

    // FIRST: Load from SharedPreferences for immediate UI
    await _loadFromSharedPreferences();

    // SECOND: Fetch from API to ensure we have latest data
    await _loadFromApi();

    AppLogger.i('✅ [SettingsScreen] All settings loaded successfully', tag: 'SettingsScreen');

  } catch (e) {
    AppLogger.e('❌ [SettingsScreen] Error loading user settings: $e', tag: 'SettingsScreen');
    
    // If API fails, use SharedPreferences values
    setState(() {
      // Use the values we already loaded from SharedPreferences
      _settingsLoaded = true;
    });
  } finally {
    setState(() => _isLoading = false);
  }
}

Future<void> _loadFromSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  
  setState(() {
    // Load privacy settings from SharedPreferences
    _qrCodeVisibility = prefs.getBool('qr_code_visibility') ?? true; // Default to true if null
    _twoFactorAuth = prefs.getBool('two_factor_auth') ?? false;
    
    // Load notification settings from SharedPreferences
    _pushNotifications = prefs.getBool('push_notifications') ?? true;
    _foundItemAlerts = prefs.getBool('found_item_alerts') ?? true;
    _messageNotifications = prefs.getBool('message_notifications') ?? true;
    _scanNotifications = prefs.getBool('scan_notifications') ?? false;
    _soundVibration = prefs.getBool('sound_vibration') ?? true;
  });

  AppLogger.i('🔍 [SettingsScreen] SharedPreferences values:', tag: 'SettingsScreen');
  AppLogger.i('🔍 [SettingsScreen] QR Visibility (SharedPref): $_qrCodeVisibility', tag: 'SettingsScreen');
  AppLogger.i('🔍 [SettingsScreen] Two Factor (SharedPref): $_twoFactorAuth', tag: 'SettingsScreen');
}

Future<void> _loadFromApi() async {
  try {
    final settings = await _settingsApi.getUserSettings();
    
    AppLogger.i('🔍 [SettingsScreen] API Response: $settings', tag: 'SettingsScreen');
    
    // Extract privacy settings from API
    final privacy = settings['privacy'] ?? {};
    final bool apiQrVisibility = privacy['qr_code_visibility'] ?? true;
    final bool apiTwoFactor = privacy['two_factor_auth'] ?? false;
    
    AppLogger.i('🔍 [SettingsScreen] API QR Visibility: $apiQrVisibility', tag: 'SettingsScreen');
    AppLogger.i('🔍 [SettingsScreen] API Two Factor: $apiTwoFactor', tag: 'SettingsScreen');

    // Only update if API values are different from current values
    if (_qrCodeVisibility != apiQrVisibility || _twoFactorAuth != apiTwoFactor) {
      setState(() {
        _qrCodeVisibility = apiQrVisibility;
        _twoFactorAuth = apiTwoFactor;
      });
      
      // Update SharedPreferences with API data
      await ApiService.updatePrivacySettings(
        qrCodeVisibility: _qrCodeVisibility!,
        profileVisibility: 'only_known_users',
        twoFactorAuth: _twoFactorAuth!,
      );
    }

    // Update notification settings
    final notifications = settings['notifications'] ?? {};
    setState(() {
      _pushNotifications = notifications['push_notifications'] ?? true;
      _foundItemAlerts = notifications['found_item_alerts'] ?? true;
      _messageNotifications = notifications['message_notifications'] ?? true;
      _scanNotifications = notifications['scan_notifications'] ?? false;
      _soundVibration = notifications['sound_vibration'] ?? true;
    });

    await ApiService.updateNotificationSettings(
      pushNotifications: _pushNotifications!,
      foundItemAlerts: _foundItemAlerts!,
      messageNotifications: _messageNotifications!,
      scanNotifications: _scanNotifications!,
      soundVibration: _soundVibration!,
    );

    _settingsLoaded = true;

    // Debug stored data
    await ApiService.debugStoredData();
  } catch (e) {
    AppLogger.e('❌ [SettingsScreen] Error loading from API: $e', tag: 'SettingsScreen');
    // Don't throw, just continue with SharedPreferences values
    _settingsLoaded = true;
  }
}

  void _onNavItemTapped(int index) {
    if (index == _currentNavIndex) return;
    
    switch (index) {
      case 0: // Dashboard
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
        break;
      case 1: // Lost & Found
        Navigator.pushNamedAndRemoveUntil(context, '/lost-found', (route) => false);
        break;
      case 2: // Messages
        Navigator.pushNamedAndRemoveUntil(context, '/messages', (route) => false);
        break;
      case 3: // Settings - already here
        break;
    }
  }

  // Update notification settings with API call
  Future<void> _updateNotificationSettings() async {
    if (_updatingSettings || _pushNotifications == null) return;
    
    setState(() => _updatingSettings = true);
    
    try {
      AppLogger.i('🔔 [SettingsScreen] Updating notification settings...', tag: 'SettingsScreen');
      
      // FIRST: Update SharedPreferences immediately for responsive UI
      await ApiService.updateNotificationSettings(
        pushNotifications: _pushNotifications!,
        foundItemAlerts: _foundItemAlerts!,
        messageNotifications: _messageNotifications!,
        scanNotifications: _scanNotifications!,
        soundVibration: _soundVibration!,
      );

      AppLogger.i('✅ [SettingsScreen] SharedPreferences updated immediately', tag: 'SettingsScreen');
      
      // SECOND: Update API
      await _settingsApi.updateNotificationPreferences(
        pushNotifications: _pushNotifications!,
        foundItemAlerts: _foundItemAlerts!,
        messageNotifications: _messageNotifications!,
        scanNotifications: _scanNotifications!,
        soundVibration: _soundVibration!,
      );
      
      AppLogger.i('✅ [SettingsScreen] API notification settings updated successfully', tag: 'SettingsScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notification settings updated'),
            backgroundColor: theme.SettingsColors.success,
          ),
        );
      }
    } catch (e) {
      AppLogger.e('❌ [SettingsScreen] Failed to update notification settings: $e', tag: 'SettingsScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update notification settings: $e'),
            backgroundColor: theme.SettingsColors.error,
          ),
        );
      }
      // Revert changes on error - reload from API
      AppLogger.i('🔄 [SettingsScreen] Reloading settings due to error...', tag: 'SettingsScreen');
      await _loadFromApi();
    } finally {
      setState(() => _updatingSettings = false);
    }
  }

  // Update privacy settings with API call
  Future<void> _updatePrivacySettings() async {
    if (_updatingSettings || _qrCodeVisibility == null) return;
    
    setState(() => _updatingSettings = true);
    
    try {
      AppLogger.i('🔒 [SettingsScreen] Updating privacy settings...', tag: 'SettingsScreen');
      AppLogger.i('🔒 [SettingsScreen] Current QR Visibility before update: $_qrCodeVisibility', tag: 'SettingsScreen');
      AppLogger.i('🔒 [SettingsScreen] Current Two Factor Auth before update: $_twoFactorAuth', tag: 'SettingsScreen');
      
      // FIRST: Update SharedPreferences immediately for responsive UI
      await ApiService.updatePrivacySettings(
        qrCodeVisibility: _qrCodeVisibility!,
        profileVisibility: 'only_known_users',
        twoFactorAuth: _twoFactorAuth!,
      );

      AppLogger.i('✅ [SettingsScreen] SharedPreferences updated immediately', tag: 'SettingsScreen');
      AppLogger.i('✅ [SettingsScreen] QR Visibility after SharedPref update: $_qrCodeVisibility', tag: 'SettingsScreen');
      
      // SECOND: Update API
      await _settingsApi.updatePrivacySettings(
        qrCodeVisibility: _qrCodeVisibility!,
        profileVisibility: 'only_known_users',
        twoFactorAuth: _twoFactorAuth!,
      );
      
      AppLogger.i('✅ [SettingsScreen] API privacy settings updated successfully', tag: 'SettingsScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Privacy settings updated'),
            backgroundColor: theme.SettingsColors.success,
          ),
        );
      }
    } catch (e) {
      AppLogger.e('❌ [SettingsScreen] Failed to update privacy settings: $e', tag: 'SettingsScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update privacy settings: $e'),
            backgroundColor: theme.SettingsColors.error,
          ),
        );
      }
      // Revert changes on error - reload from API
      AppLogger.i('🔄 [SettingsScreen] Reloading settings due to error...', tag: 'SettingsScreen');
      await _loadFromApi();
    } finally {
      setState(() => _updatingSettings = false);
    }
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.SettingsColors.surface,
        borderRadius: theme.SettingsBorderRadius.sectionRadius,
        boxShadow: theme.SettingsShadows.sectionShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.SettingsColors.primaryContainer,
            ),
            child: Icon(
              Icons.person_rounded,
              size: 32,
              color: theme.SettingsColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName,
                  style: theme.SettingsTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _userEmail,
                  style: theme.SettingsTextStyles.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  _userDepartment,
                  style: theme.SettingsTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _editProfile,
            icon: Icon(
              Icons.edit_rounded,
              color: theme.SettingsColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.SettingsColors.sectionBackground,
        borderRadius: theme.SettingsBorderRadius.sectionRadius,
        boxShadow: theme.SettingsShadows.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.SettingsTextStyles.sectionHeader,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required Widget trailing,
    String? subtitle,
    VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: Text(title, style: theme.SettingsTextStyles.titleMedium),
          subtitle: subtitle != null 
              ? Text(subtitle, style: theme.SettingsTextStyles.bodyMedium)
              : null,
          trailing: trailing,
          onTap: onTap,
        ),
        if (showDivider) 
          const Divider(height: 1, indent: 16),
      ],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool? value,
    required ValueChanged<bool> onChanged,
    String? subtitle,
    bool showDivider = true,
  }) {
    // Show loading if value is null (not loaded yet)
    if (value == null) {
      AppLogger.i('⏳ [SettingsScreen] $title: Loading...', tag: 'SettingsScreen');
      return _buildSettingTile(
        title: title,
        subtitle: subtitle,
        trailing: SizedBox(
          width: 48,
          height: 24,
          child: Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.SettingsColors.primary,
              ),
            ),
          ),
        ),
        onTap: null,
        showDivider: showDivider,
      );
    }

    AppLogger.i('🎛️ [SettingsScreen] $title: $value', tag: 'SettingsScreen');
    
    return _buildSettingTile(
      title: title,
      subtitle: subtitle,
      trailing: _updatingSettings 
          ? SizedBox(
              width: 48,
              height: 24,
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.SettingsColors.primary,
                  ),
                ),
              ),
            )
          : Switch(
              value: value,
              onChanged: (newValue) {
                AppLogger.i('🔄 [SettingsScreen] $title toggled from $value to $newValue', tag: 'SettingsScreen');
                onChanged(newValue);
              },
              activeColor: theme.SettingsColors.primary,
            ),
      onTap: () {
        AppLogger.i('🔄 [SettingsScreen] $title tapped, toggling from $value to ${!value}', tag: 'SettingsScreen');
        onChanged(!value);
      },
      showDivider: showDivider,
    );
  }

  Widget _buildActionTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
    bool showDivider = true,
  }) {
    return _buildSettingTile(
      title: title,
      trailing: Icon(
        icon,
        color: color ?? theme.SettingsColors.onSurfaceVariant,
        size: 20,
      ),
      onTap: onTap,
      showDivider: showDivider,
    );
  }

  // Action Methods
  void _editProfile() {
    AppLogger.i('👤 [SettingsScreen] Edit profile tapped', tag: 'SettingsScreen');
    _showComingSoonSnackbar();
  }

  void _changePassword() {
    AppLogger.i('🔑 [SettingsScreen] Change password tapped', tag: 'SettingsScreen');
    _showComingSoonSnackbar();
  }

  void _manageLinkedAccounts() {
    AppLogger.i('🔗 [SettingsScreen] Manage linked accounts tapped', tag: 'SettingsScreen');
    _showComingSoonSnackbar();
  }

  void _showComingSoonSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Feature coming soon!'),
        backgroundColor: theme.SettingsColors.warning,
      ),
    );
  }

  Future<void> _clearCache() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear all cached data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      try {
        AppLogger.i('🧹 [SettingsScreen] Clearing cache...', tag: 'SettingsScreen');
        await _settingsApi.clearCache();
        setState(() => _cacheSize = '0 MB');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cache cleared successfully'),
            backgroundColor: theme.SettingsColors.success,
          ),
        );
        
        AppLogger.i('✅ [SettingsScreen] Cache cleared successfully', tag: 'SettingsScreen');
      } catch (e) {
        AppLogger.e('❌ [SettingsScreen] Failed to clear cache: $e', tag: 'SettingsScreen');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to clear cache: $e'),
            backgroundColor: theme.SettingsColors.error,
          ),
        );
      }
    }
  }

  Future<void> _downloadMyData() async {
    try {
      setState(() => _isLoading = true);
      AppLogger.i('📥 [SettingsScreen] Downloading user data...', tag: 'SettingsScreen');
      final result = await _settingsApi.downloadUserData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data export initiated: ${result['msg']}'),
          backgroundColor: theme.SettingsColors.success,
        ),
      );
      
      AppLogger.i('✅ [SettingsScreen] Download my data tapped: $result', tag: 'SettingsScreen');
    } catch (e) {
      AppLogger.e('❌ [SettingsScreen] Failed to download data: $e', tag: 'SettingsScreen');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to download data: $e'),
          backgroundColor: theme.SettingsColors.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _logout() {
    AppLogger.i('🚪 [SettingsScreen] Logout initiated', tag: 'SettingsScreen');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performLogout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _deleteAccount() {
    AppLogger.i('🗑️ [SettingsScreen] Delete account initiated', tag: 'SettingsScreen');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('This will permanently delete your account and all associated data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performAccountDeletion();
            },
            child: const Text(
              'Delete Account',
              style: TextStyle(color: theme.SettingsColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performAccountDeletion() async {
    try {
      setState(() => _isLoading = true);
      AppLogger.i('🗑️ [SettingsScreen] Performing account deletion...', tag: 'SettingsScreen');
      await _settingsApi.deleteAccount();
      
      // Clear local storage and navigate to login
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
      
      AppLogger.i('✅ [SettingsScreen] Account deletion completed', tag: 'SettingsScreen');
    } catch (e) {
      AppLogger.e('❌ [SettingsScreen] Failed to delete account: $e', tag: 'SettingsScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete account: $e'),
            backgroundColor: theme.SettingsColors.error,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performLogout() async {
    AppLogger.i('🚪 [SettingsScreen] Performing logout...', tag: 'SettingsScreen');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLogger.i('🏗️ [SettingsScreen] Building widget - isLoading: $_isLoading, settingsLoaded: $_settingsLoaded', tag: 'SettingsScreen');
    
    // Show loading screen until settings are loaded
    if (_isLoading || !_settingsLoaded) {
      AppLogger.i('⏳ [SettingsScreen] Showing loading screen', tag: 'SettingsScreen');
      return Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          backgroundColor: theme.SettingsColors.surface,
          foregroundColor: theme.SettingsColors.onSurface,
          elevation: 0,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading settings...'),
            ],
          ),
        ),
      );
    }

    AppLogger.i('🎯 [SettingsScreen] Building main settings screen', tag: 'SettingsScreen');
    AppLogger.i('🎯 [SettingsScreen] Current QR Visibility in UI: $_qrCodeVisibility', tag: 'SettingsScreen');
    AppLogger.i('🎯 [SettingsScreen] Current Two Factor Auth in UI: $_twoFactorAuth', tag: 'SettingsScreen');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: theme.SettingsColors.surface,
        foregroundColor: theme.SettingsColors.onSurface,
        elevation: 0,
      ),
      body: Container(
        color: theme.SettingsColors.background,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Profile Header
                    _buildProfileHeader(),
                    const SizedBox(height: 24),

                    // Account Settings
                    _buildSection(
                      title: 'Account Settings',
                      children: [
                        _buildActionTile(
                          title: 'Change Password',
                          icon: Icons.lock_rounded,
                          onTap: _changePassword,
                        ),
                        _buildActionTile(
                          title: 'Manage Linked Accounts',
                          icon: Icons.link_rounded,
                          onTap: _manageLinkedAccounts,
                          showDivider: false,
                        ),
                      ],
                    ),

                    // Notifications
                    _buildSection(
                      title: 'Notifications',
                      children: [
                        _buildSwitchTile(
                          title: 'Push Notifications',
                          value: _pushNotifications,
                          onChanged: (value) {
                            setState(() => _pushNotifications = value);
                            _updateNotificationSettings();
                          },
                          subtitle: 'Receive app notifications',
                        ),
                        _buildSwitchTile(
                          title: 'Found Item Alerts',
                          value: _foundItemAlerts,
                          onChanged: (value) {
                            setState(() => _foundItemAlerts = value);
                            _updateNotificationSettings();
                          },
                          subtitle: 'Notify when someone reports your item',
                        ),
                        _buildSwitchTile(
                          title: 'Message Notifications',
                          value: _messageNotifications,
                          onChanged: (value) {
                            setState(() => _messageNotifications = value);
                            _updateNotificationSettings();
                          },
                          subtitle: 'Notify for new chat messages',
                        ),
                        _buildSwitchTile(
                          title: 'Scan Notifications',
                          value: _scanNotifications,
                          onChanged: (value) {
                            setState(() => _scanNotifications = value);
                            _updateNotificationSettings();
                          },
                          subtitle: 'Notify when QR code is scanned',
                        ),
                        _buildSwitchTile(
                          title: 'Sound & Vibration',
                          value: _soundVibration,
                          onChanged: (value) {
                            setState(() => _soundVibration = value);
                            _updateNotificationSettings();
                          },
                          subtitle: 'Play sounds for notifications',
                          showDivider: false,
                        ),
                      ],
                    ),

                    // Privacy & Security
                    _buildSection(
                      title: 'Privacy & Security',
                      children: [
                        _buildSwitchTile(
                          title: 'QR Code Visibility',
                          value: _qrCodeVisibility,
                          onChanged: (value) {
                            setState(() => _qrCodeVisibility = value);
                            _updatePrivacySettings();
                          },
                          subtitle: 'Allow others to scan your QR code',
                        ),
                        _buildSwitchTile(
                          title: 'Two-Factor Authentication',
                          value: _twoFactorAuth,
                          onChanged: (value) {
                            setState(() => _twoFactorAuth = value);
                            _updatePrivacySettings();
                          },
                          subtitle: 'Add extra security to your account',
                          showDivider: false,
                        ),
                      ],
                    ),

                    // Data & Storage
                    _buildSection(
                      title: 'Data & Storage',
                      children: [
                        _buildSettingTile(
                          title: 'Clear Cache',
                          subtitle: 'Currently using $_cacheSize',
                          trailing: Icon(
                            Icons.cleaning_services_rounded,
                            color: theme.SettingsColors.onSurfaceVariant,
                          ),
                          onTap: _clearCache,
                        ),
                        _buildActionTile(
                          title: 'Download My Data',
                          icon: Icons.download_rounded,
                          onTap: _downloadMyData,
                          showDivider: false,
                        ),
                      ],
                    ),

                    // Support & Legal
                    _buildSection(
                      title: 'Support & Legal',
                      children: [
                        _buildActionTile(
                          title: 'Help Center',
                          icon: Icons.help_rounded,
                          onTap: () => _showComingSoonSnackbar(),
                        ),
                        _buildActionTile(
                          title: 'Contact Support',
                          icon: Icons.support_agent_rounded,
                          onTap: () => _showComingSoonSnackbar(),
                        ),
                        _buildActionTile(
                          title: 'Terms & Privacy Policy',
                          icon: Icons.description_rounded,
                          onTap: () => _showComingSoonSnackbar(),
                          showDivider: false,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Logout Button
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton(
                        onPressed: _logout,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.SettingsColors.onSurface,
                          side: BorderSide(color: theme.SettingsColors.outline),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: theme.SettingsBorderRadius.buttonRadius,
                          ),
                        ),
                        child: const Text('Logout'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Delete Account Button
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton(
                        onPressed: _deleteAccount,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.SettingsColors.error,
                          side: BorderSide(color: theme.SettingsColors.error.withOpacity(0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: theme.SettingsBorderRadius.buttonRadius,
                          ),
                        ),
                        child: const Text('Delete Account'),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Bottom Navigation
            CustomBottomNav(
              currentIndex: _currentNavIndex,
              onTap: _onNavItemTapped,
            ),
          ],
        ),
      ),
    );
  }
}
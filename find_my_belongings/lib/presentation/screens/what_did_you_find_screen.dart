// lib/presentation/screens/what_did_you_find_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/found_item_colors.dart';
import 'found_item_report_screen.dart';

class WhatDidYouFindScreen extends StatefulWidget {
  final Map<String, dynamic>? scannedOwner;
  final Map<String, dynamic>? loggedUser;

  const WhatDidYouFindScreen({
    super.key,
    this.scannedOwner,
    this.loggedUser,
  });

  @override
  State<WhatDidYouFindScreen> createState() => _WhatDidYouFindScreenState();
}

class _WhatDidYouFindScreenState extends State<WhatDidYouFindScreen> {
  String? _selectedCategory;
  final List<FoundItemCategory> _categories = [
    FoundItemCategory(
      id: 'electronics',
      title: 'Electronics',
      subtitle: 'Phone, Laptop, Headphones',
      icon: Icons.phone_iphone_rounded,
      gradient: [Color(0xFF007AFF), Color(0xFF5856D6)],
    ),
    FoundItemCategory(
      id: 'accessories',
      title: 'Accessories',
      subtitle: 'Watch, Jewelry, Glasses',
      icon: Icons.watch_rounded,
      gradient: [Color(0xFFFF2D55), Color(0xFFFF9500)],
    ),
    FoundItemCategory(
      id: 'clothing',
      title: 'Clothing',
      subtitle: 'Jacket, Hat, Scarf',
      icon: Icons.checkroom_rounded,
      gradient: [Color(0xFF34C759), Color(0xFF32D74B)],
    ),
    FoundItemCategory(
      id: 'bags',
      title: 'Bags',
      subtitle: 'Purse, Backpack, Wallet',
      icon: Icons.work_rounded,
      gradient: [Color(0xFFFF9500), Color(0xFFFFD60A)],
    ),
    FoundItemCategory(
      id: 'documents',
      title: 'Documents',
      subtitle: 'ID, Passport, Books',
      icon: Icons.description_rounded,
      gradient: [Color(0xFFBF5AF2), Color(0xFFAF52DE)],
    ),
    FoundItemCategory(
      id: 'other',
      title: 'Other',
      subtitle: 'Keys, Water bottle, etc.',
      icon: Icons.category_rounded,
      gradient: [Color(0xFF8E8E93), Color(0xFF636366)],
    ),
  ];

  // Method to get logged user info from SharedPreferences
  Future<Map<String, dynamic>> _getLoggedUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Debug: Print all stored preferences
    print('=== SharedPreferences Debug ===');
    print('All keys: ${prefs.getKeys()}');
    print('userName: ${prefs.getString('userName')}');
    print('userEmail: ${prefs.getString('userEmail')}');
    print('userId: ${prefs.getString('userId')}');
    print('department: ${prefs.getString('userDepartment')}');
    print('phone: ${prefs.getString('phone')}');
    print('==============================');
    
    // Return user info from SharedPreferences with fallbacks
    return {
      'name': prefs.getString('userName') ?? 
              prefs.getString('user_name') ?? 
              'Unknown User',
      'email': prefs.getString('userEmail') ?? 
               prefs.getString('user_email') ?? 
               'unknown@example.com',
      'userId': prefs.getString('userId') ?? 
                prefs.getString('user_id') ?? 
                'unknown_user_${DateTime.now().millisecondsSinceEpoch}',
      'department': prefs.getString('userDepartment') ??
             prefs.getString('user_department') ??
             prefs.getString('department') ??
             'Unknown Department',
      'phone': prefs.getString('phone') ?? '',
    };
  }

  void _onCategorySelected(String categoryId) {
    setState(() {
      _selectedCategory = categoryId;
    });
  }

void _onContinuePressed() async {
    final prefs = await SharedPreferences.getInstance();
  if (_selectedCategory != null) {
    final selectedCategory = _categories.firstWhere((cat) => cat.id == _selectedCategory);

    // Get logged user info - first from props, then from SharedPreferences
    final loggedUserFromPrefs = await _getLoggedUserInfo();
    final loggedUser = widget.loggedUser ?? loggedUserFromPrefs;
    
    // Ensure we have userIds with fallbacks
    final scannedUserId = widget.scannedOwner?['userId'] ?? 'unknown_owner_${DateTime.now().millisecondsSinceEpoch}';
    final loggedUserId = loggedUser['userId'] ?? 'unknown_finder_${DateTime.now().millisecondsSinceEpoch}';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoundItemReportScreen(
          itemDetails: {
            'id': 'found_${selectedCategory.id}_${DateTime.now().millisecondsSinceEpoch}',
            'name': 'Found ${selectedCategory.title} Item',
            'category': selectedCategory.title,
            'description': 'Item found from ${selectedCategory.title} category',
          },
          userInfo: {
            'name': loggedUser['userName'] ?? loggedUser['name'] ?? 'Finder',
            'department': prefs.getString('userDepartment') ??
             prefs.getString('user_department') ??
             prefs.getString('department') ??
             'Unknown Department',
            'email': loggedUser['userEmail'] ?? loggedUser['email'] ?? 'finder@example.com',
            'phone': loggedUser['phone'] ?? '',
            'userId': loggedUserId,
          },
          itemOwnerInfo: {
            'name': widget.scannedOwner?['ownerName'] ?? widget.scannedOwner?['name'] ?? 'Unknown Owner', // Fixed this line
            'department': widget.scannedOwner?['department'] ?? 'Unknown Department', // Make sure this key exists
            'email': widget.scannedOwner?['ownerEmail'] ?? widget.scannedOwner?['email'] ?? 'unknown@example.com', // Fixed this line
            'phone': widget.scannedOwner?['phone'] ?? '',
            'userId': scannedUserId,
          },
        ),
      ),
    );
  }
}

void _onNotFromThisPressed() async {
    final prefs = await SharedPreferences.getInstance();
  // Get logged user info - first from props, then from SharedPreferences
  final loggedUserFromPrefs = await _getLoggedUserInfo();
  final loggedUser = widget.loggedUser ?? loggedUserFromPrefs;

  // Ensure we have userIds with fallbacks
  final scannedUserId = widget.scannedOwner?['userId'] ?? 'unknown_owner_${DateTime.now().millisecondsSinceEpoch}';
  final loggedUserId = loggedUser['userId'] ?? 'unknown_finder_${DateTime.now().millisecondsSinceEpoch}';

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FoundItemReportScreen(
        itemDetails: {
          'id': 'found_other_${DateTime.now().millisecondsSinceEpoch}',
          'name': 'Found Other Item',
          'category': 'Other',
          'description': 'Item found from Other category',
        },
        userInfo: {
          'name': loggedUser['userName'] ?? loggedUser['name'] ?? 'Finder',
          'department': prefs.getString('userDepartment') ??
             prefs.getString('user_department') ??
             prefs.getString('department') ??
             'Unknown Department',
          'email': loggedUser['userEmail'] ?? loggedUser['email'] ?? 'finder@example.com',
          'phone': loggedUser['phone'] ?? '',
          'userId': loggedUserId,
        },
        itemOwnerInfo: {
          'name': widget.scannedOwner?['ownerName'] ?? widget.scannedOwner?['name'] ?? 'Item Owner', // Fixed
          'department': widget.scannedOwner?['department'] ?? 'Unknown Department', // Make sure this key exists
          'email': widget.scannedOwner?['ownerEmail'] ?? widget.scannedOwner?['email'] ?? 'owner@example.com', // Fixed
          'phone': widget.scannedOwner?['phone'] ?? '',
          'userId': scannedUserId,
        },
      ),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoundItemColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar with Blur Effect
          SliverAppBar(
            backgroundColor: FoundItemColors.appBarBackground,
            foregroundColor: FoundItemColors.appBarIcon,
            elevation: 0,
            centerTitle: true,
            pinned: true,
            floating: true,
            title: const Text(
              'What Did You Find?',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: FoundItemColors.appBarTitle,
                letterSpacing: -0.41,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Progress Indicator - Apple Style
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: FoundItemColors.progressBackground,
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: 0.33,
                      child: Container(
                        decoration: BoxDecoration(
                          color: FoundItemColors.progressFill,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Header with Premium Typography
                  _buildHeader(),

                  const SizedBox(height: 32),

                  // Categories Grid - Compact Design
                  _buildCategoriesGrid(),

                  const SizedBox(height: 24),

                  // "Not from this" option
                  _buildNotFromThisOption(),

                  const SizedBox(height: 40),

                  // Continue Button - Tesla Style
                  _buildContinueButton(),

                  const SizedBox(height: 32),

                  // Step Indicator
                  _buildStepIndicator(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Title with Gradient
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFAAAAAA)],
            stops: [0.0, 1.0],
          ).createShader(bounds),
          child: Text(
            'Select Category',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Subtitle
        Text(
          'Choose the category that best describes the item you found. This helps us connect you with the owner faster.',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: FoundItemColors.subtitleText,
            height: 1.4,
            letterSpacing: -0.41,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85, // More compact cards
      ),
      itemCount: _categories.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = _selectedCategory == category.id;
        
        return _CategoryCard(
          category: category,
          isSelected: isSelected,
          onTap: () => _onCategorySelected(category.id),
        );
      },
    );
  }

  Widget _buildNotFromThisOption() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: FoundItemColors.glassEffect1,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: FoundItemColors.cardBorder,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: _onNotFromThisPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Not from this list',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: FoundItemColors.titleText,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: FoundItemColors.subtitleText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: _selectedCategory != null
              ? const LinearGradient(
                  colors: [Color(0xFF007AFF), Color(0xFF5856D6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: _selectedCategory != null ? null : FoundItemColors.buttonDisabledBackground,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _selectedCategory != null
              ? [
                  BoxShadow(
                    color: FoundItemColors.selectedCardShadow,
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _selectedCategory != null ? _onContinuePressed : null,
            borderRadius: BorderRadius.circular(14),
            child: Center(
              child: Text(
                'Continue',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: _selectedCategory != null 
                      ? FoundItemColors.buttonText 
                      : FoundItemColors.buttonDisabledText,
                  letterSpacing: -0.41,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: FoundItemColors.glassEffect1,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Step 1 of 3',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: FoundItemColors.subtitleText,
            letterSpacing: -0.15,
          ),
        ),
      ),
    );
  }
}

class FoundItemCategory {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;

  const FoundItemCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}

class _CategoryCard extends StatelessWidget {
  final FoundItemCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: category.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : FoundItemColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
              ? FoundItemColors.selectedCardBorder 
              : FoundItemColors.cardBorder,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected 
                ? FoundItemColors.selectedCardShadow 
                : FoundItemColors.cardShadow,
            blurRadius: isSelected ? 20 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon with animated background
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.2)
                        : FoundItemColors.glassEffect2,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected 
                          ? Colors.white.withOpacity(0.3)
                          : FoundItemColors.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    category.icon,
                    size: 20,
                    color: isSelected 
                        ? Colors.white 
                        : FoundItemColors.iconDefault,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Title
                Text(
                  category.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : FoundItemColors.titleText,
                    letterSpacing: -0.08,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 4),
                
                // Subtitle
                Text(
                  category.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: isSelected ? Colors.white.withOpacity(0.8) : FoundItemColors.subtitleText,
                    letterSpacing: -0.24,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
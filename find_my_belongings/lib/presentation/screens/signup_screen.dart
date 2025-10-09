// lib/presentation/screens/signup_screen.dart
import 'package:flutter/material.dart';
import '../../core/logger.dart';
import '../widgets/auth_header.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../widgets/social_login_buttons.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/signup_progress_indicator.dart';
import '../../data/services/signUpAPI.dart';



class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();
  
  // Account Details
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  // Contact Details
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _alternateEmailController = TextEditingController();
  
  // Optional Info
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  
  // Profile & Identification
  final TextEditingController _addressController = TextEditingController();
  String? _profileImagePath;
  
  int _currentStep = 0;
  bool _loading = false;
  final List<FocusNode> _focusNodes = List.generate(10, (index) => FocusNode());

  final List<String> _stepTitles = [
    'Account Details',
    'Contact Information',
    'Additional Information',
    'Profile Setup'
  ];

  void _nextStep() {
    if (_validateCurrentStep()) {
      if (_currentStep < 3) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
        setState(() => _currentStep++);
      } else {
        _completeSignup();
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0: // Account Details
        if (_fullNameController.text.isEmpty) {
          _showError('Please enter your full name');
          return false;
        }
        if (_emailController.text.isEmpty || 
            !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_emailController.text)) {
          _showError('Please enter a valid email address');
          return false;
        }
        if (_passwordController.text.length < 6) {
          _showError('Password must be at least 6 characters');
          return false;
        }
        if (_passwordController.text != _confirmPasswordController.text) {
          _showError('Passwords do not match');
          return false;
        }
        return true;
      
      case 1: // Contact Details
        // Phone is optional, no validation needed
        return true;
      
      case 2: // Optional Info
        // All fields optional
        return true;
      
      case 3: // Profile Setup
        // All fields optional
        return true;
      
      default:
        return false;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

void _completeSignup() async {
  if (_validateCurrentStep()) {
    setState(() => _loading = true);

    final result = await ApiService.signup(
      fullName: _fullNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      alternateEmail: _alternateEmailController.text,
      studentId: _studentIdController.text,
      department: _departmentController.text,
      organization: _organizationController.text,
      address: _addressController.text,
      profileImage: _profileImagePath,
    );

    setState(() => _loading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Signup successful!'),
          backgroundColor: Colors.green,
        ),
      );
      // Store token in SharedPreferences and navigate to home
      final token = result['data']['token'];
      print('JWT Token: $token');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  void _handleGoogleSignup() {
    AppLogger.i('Google signup initiated', tag: 'SignupScreen');
    // TODO: Implement Google Sign-In
  }

  void _handleAppleSignup() {
    AppLogger.i('Apple signup initiated', tag: 'SignupScreen');
    // TODO: Implement Apple Sign-In
  }

  void _pickProfileImage() {
    AppLogger.i('Profile image picker opened', tag: 'SignupScreen');
    // TODO: Implement image picker
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var node in _focusNodes) {
      node.dispose();
    }
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _alternateEmailController.dispose();
    _studentIdController.dispose();
    _departmentController.dispose();
    _organizationController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _loading,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  
                  // Back button
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  
                  const SizedBox(height: 20),

                  // Header
                  const AuthHeader(
                    title: 'Create Account',
                    subtitle: 'Join Find My Belongings to secure your items with QR codes',
                  ),

                  const SizedBox(height: 32),

                  // Progress Indicator
                  SignupProgressIndicator(
                    currentStep: _currentStep,
                    stepTitles: _stepTitles,
                  ),

                  const SizedBox(height: 32),

                  // Form Steps
                  SizedBox(
                    height: 400,
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        // Step 1: Account Details
                        _buildAccountDetailsStep(),
                        
                        // Step 2: Contact Details
                        _buildContactDetailsStep(),
                        
                        // Step 3: Optional Info
                        _buildOptionalInfoStep(),
                        
                        // Step 4: Profile Setup
                        _buildProfileSetupStep(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Navigation Buttons
                  Row(
                    children: [
                      if (_currentStep > 0)
                        Expanded(
                          child: CustomButton(
                            text: 'Back',
                            onPressed: _previousStep,
                            variant: ButtonVariant.outlined,
                          ),
                        ),
                      if (_currentStep > 0) const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: _currentStep == 3 ? 'Create Account' : 'Continue',
                          onPressed: _nextStep,
                          variant: ButtonVariant.filled,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Social Signup
                  SocialLoginButtons(
                    onGoogleLogin: _handleGoogleSignup,
                    onAppleLogin: _handleAppleSignup,
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountDetailsStep() {
    return Column(
      children: [
        CustomTextField(
          controller: _fullNameController,
          hintText: 'Full Name',
          prefixIcon: Icons.person_rounded,
          focusNode: _focusNodes[0],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[1].requestFocus(),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your full name';
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _emailController,
          hintText: 'Email Address',
          prefixIcon: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
          focusNode: _focusNodes[1],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[2].requestFocus(),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your email';
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _passwordController,
          hintText: 'Password',
          prefixIcon: Icons.lock_rounded,
          obscureText: true,
          focusNode: _focusNodes[2],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[3].requestFocus(),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter password';
            if (value.length < 6) return 'Password must be 6+ characters';
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _confirmPasswordController,
          hintText: 'Confirm Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
          focusNode: _focusNodes[3],
          textInputAction: TextInputAction.done,
          validator: (value) {
            if (value != _passwordController.text) return 'Passwords do not match';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildContactDetailsStep() {
    return Column(
      children: [
        CustomTextField(
          controller: _phoneController,
          hintText: 'Phone Number (Optional)',
          prefixIcon: Icons.phone_rounded,
          keyboardType: TextInputType.phone,
          focusNode: _focusNodes[4],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[5].requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _alternateEmailController,
          hintText: 'Alternate Email (Optional)',
          prefixIcon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
          focusNode: _focusNodes[5],
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Additional contact methods help finders reach you faster when your items are found.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOptionalInfoStep() {
    return Column(
      children: [
        CustomTextField(
          controller: _studentIdController,
          hintText: 'Student/Employee ID (Optional)',
          prefixIcon: Icons.badge_rounded,
          focusNode: _focusNodes[6],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[7].requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _departmentController,
          hintText: 'Department/Class (Optional)',
          prefixIcon: Icons.school_rounded,
          focusNode: _focusNodes[7],
          textInputAction: TextInputAction.next,
          onEditingComplete: () => _focusNodes[8].requestFocus(),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _organizationController,
          hintText: 'Organization Name (Optional)',
          prefixIcon: Icons.business_rounded,
          focusNode: _focusNodes[8],
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'This information helps identify you and makes it easier to return your belongings.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileSetupStep() {
    return Column(
      children: [
        // Profile Photo
        GestureDetector(
          onTap: _pickProfileImage,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: _profileImagePath == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_rounded,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 30,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add Photo',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset(
                      _profileImagePath!,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        CustomTextField(
          controller: _addressController,
          hintText: 'Address (Optional)',
          prefixIcon: Icons.home_rounded,
          focusNode: _focusNodes[9],
          textInputAction: TextInputAction.done,
        //   maxLines: 2,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Your Personal QR Code',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'After signing up, you\'ll receive a unique QR code that can be attached to your belongings. When scanned, it will show your contact information to help return lost items.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
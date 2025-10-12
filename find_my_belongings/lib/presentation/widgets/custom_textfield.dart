// lib/presentation/widgets/custom_textfield.dart
import 'package:flutter/material.dart';
import '../../core/theme/auth_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;
  final FocusNode? focusNode;
  final bool readOnly;       // ✅ Added
  final bool enabled;        // ✅ Added
  final int? maxLength;      // ✅ Added
  final Widget? suffixIcon;  // ✅ Added

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onEditingComplete,
    this.focusNode,
    this.readOnly = false,   // ✅ Default false
    this.enabled = true,     // ✅ Default true
    this.maxLength,
    this.suffixIcon,         // ✅ Accept external suffix
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isFocused = false;
  bool _showPassword = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Animated label
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: Text(
              widget.hintText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _isFocused ? AuthColors.primary : AuthColors.bodyText,
                fontWeight: _isFocused ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),

          // Text field
          Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: TextFormField(
              controller: widget.controller,
              obscureText: widget.obscureText && !_showPassword,
              validator: widget.validator,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onEditingComplete: widget.onEditingComplete,
              focusNode: widget.focusNode,
              readOnly: widget.readOnly,   // ✅ Added
              enabled: widget.enabled,     // ✅ Added
              maxLength: widget.maxLength, // ✅ Added
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AuthColors.titleText,
              ),
              decoration: InputDecoration(
                counterText: "", // Hide maxLength counter
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  child: Icon(
                    widget.prefixIcon,
                    size: 20,
                    color: _isFocused ? AuthColors.primary : AuthColors.icon,
                  ),
                ),
                suffixIcon: widget.suffixIcon ??
                    (widget.obscureText
                        ? IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility_off : Icons.visibility,
                              color: AuthColors.icon,
                            ),
                            onPressed: () => setState(() => _showPassword = !_showPassword),
                          )
                        : null),
                filled: true,
                fillColor: AuthColors.textFieldBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AuthColors.textFieldBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AuthColors.textFieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AuthColors.primary, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                hintText: widget.hintText,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AuthColors.textFieldHint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../utils/app_strings.dart';
import '../utils/app_theme.dart';

class LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final String? hint;
  final int? maxLength;
  final bool readOnly;
  final VoidCallback? onTap;

  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffix,
    this.hint,
    this.maxLength,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyles.label),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscureText,
            maxLength: maxLength,
            readOnly: readOnly,
            onTap: onTap,
            style: TextStyle(color: AppColors.textDark),
            decoration: AppStyles.inputDecoration(hint: hint, suffix: suffix),
          ),
        ],
      ),
    );
  }
}

class Validators {
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return tr('Please enter your {field}', {'field': tr(fieldName)});
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return tr('Please enter your {field}', {'field': tr('email')});
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return tr('Please enter a valid email');
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return tr('Please enter your {field}', {'field': tr('phone number')});
    }
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value.trim())) {
      return tr('Please enter a valid phone number');
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return tr('Please enter your {field}', {'field': tr('password')});
    }
    if (value.length < 6) {
      return tr('Password must be at least 6 characters');
    }
    return null;
  }
}

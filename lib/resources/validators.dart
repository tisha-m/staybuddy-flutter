import 'package:flutter/material.dart';

InputDecoration authInputDecoration({
  String? hintText,
  Color focusColor = const Color(0xFF428D52),
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color, width: 2),
        borderRadius: BorderRadius.circular(10),
      );

  return InputDecoration(
    hintText: hintText,
    suffixIcon: suffixIcon,
    enabledBorder: border(Colors.grey),
    focusedBorder: border(focusColor),
    errorBorder: border(Colors.red),
    focusedErrorBorder: border(Colors.red),
  );
}

class AuthValidators {
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your mobile number';
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Please enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? validatePassword(
    String? value, {
    String emptyMessage = 'Please enter your password',
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateNewPassword(String? value, String currentPassword) {
    final baseError = validatePassword(
      value,
      emptyMessage: 'Please enter your new password',
    );
    if (baseError != null) {
      return baseError;
    }
    if (value == currentPassword) {
      return 'New password must be different from current password';
    }
    return null;
  }
}

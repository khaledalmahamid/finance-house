import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';

/// Provides reusable input validation methods.
abstract final class AppValidator {
  AppValidator._();

  static String? required(
    String? value, {
    String message = 'This field is required.',
  }) {
    return value == null || value.trim().isEmpty ? message : null;
  }

  static String? email(
    String? value, {
    String message = 'Enter a valid email address.',
  }) {
    if (value == null || value.trim().isEmpty) return null;
    final valid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
    return valid ? null : message;
  }

  static String? uaeMobile(
    String? value, {
    String message = 'Enter a valid UAE mobile number.',
  }) {
    if (value == null || value.trim().isEmpty) return null;
    return value.isValidUaePhone ? null : message;
  }

  static String? minLength(String? value, int minimum, {String? message}) {
    if (value == null || value.length >= minimum) return null;
    return message ?? 'Must be at least $minimum characters.';
  }

  static String? maxLength(String? value, int maximum, {String? message}) {
    if (value == null || value.length <= maximum) return null;
    return message ?? 'Must be $maximum characters or fewer.';
  }

  static String? numeric(
    String? value, {
    String message = 'Enter a numeric value.',
  }) {
    if (value == null || value.trim().isEmpty) return null;
    return num.tryParse(value.trim()) == null ? message : null;
  }
}

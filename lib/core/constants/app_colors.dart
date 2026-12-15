import 'package:material_ui/material_ui.dart';

/// Centralizes the colors used across the application.
abstract final class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1C7FB2);
  static const Color primaryDeep = Color(0xFF123E59);
  static const Color primarySoft = Color(0xFFEAF6FB);
  static const Color brandRed = Color(0xFF761C19);

  static const Color ink = Color(0xFF17232D);
  static const Color muted = Color(0xFF71808C);
  static const Color line = Color(0xFFE5EAEE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF3F6F8);

  static const Color success = Color(0xFF16745A);
  static const Color successSoft = Color(0xFFE9F6EF);
  static const Color warning = Color(0xFFB7791F);
  static const Color warningSoft = Color(0xFFFFF7E6);
  static const Color danger = Color(0xFFBD4B46);
  static const Color dangerSoft = Color(0xFFFFF0EF);

  // Kept for compatibility with the original color constant.
  static const Color cobalt500 = primary;
}

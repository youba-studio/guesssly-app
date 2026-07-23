import 'package:flutter/material.dart';

class AppColors {
  // Light Mode Colors
  static const Color lightBg = Color(0xFFF9F7F0);
  static const Color lightFg = Color(0xFF161922);
  static const Color lightPrimary = Color(0xFF1B917E);
  static const Color lightAccent = Color(0xFFEC4877);
  static const Color lightSuccess = Color(0xFF219671);
  static const Color lightPresent = Color(0xFFF2A317);
  static const Color lightAbsent = Color(0xFF7C8290);
  static const Color lightBorder = Color(0xFFCFD2DB);
  static const Color lightKeyboardEmpty = Color(0xFFCFD2DB);

  // Dark Mode Colors
  static const Color darkBg = Color(0xFF0D1016);
  static const Color darkFg = Color(0xFFF5F1E8);
  static const Color darkPrimary = Color(0xFF1EBFA6);
  static const Color darkAccent = Color(0xFFF45384);
  static const Color darkSuccess = Color(0xFF25B588);
  static const Color darkPresent = Color(0xFFF7B02A);
  static const Color darkAbsent = Color(0xFF515761);
  static const Color darkBorder = Color(0xFF2A2F3B);
  static const Color darkKeyboardEmpty = Color(0xFF2A2F3B);

  static Color success(bool isDark) => isDark ? darkSuccess : lightSuccess;
  static Color present(bool isDark) => isDark ? darkPresent : lightPresent;
  static Color absent(bool isDark) => isDark ? darkAbsent : lightAbsent;
  static Color emptyKey(bool isDark) => isDark ? darkKeyboardEmpty : lightKeyboardEmpty;
}

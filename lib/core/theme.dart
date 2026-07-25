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

  // Premium Dark Mode Colors (Linear/Notion inspired)
  static const Color darkBg = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkCard = Color(0xFF1F2937);
  static const Color darkPrimary = Color(0xFF2563EB); // Blue Accent
  static const Color darkSuccess = Color(0xFF22C55E);
  static const Color darkPresent = Color(0xFFFACC15);
  static const Color darkDanger = Color(0xFFEF4444);
  static const Color darkFg = Color(0xFFF8FAFC); // Primary Text
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF2D3748);
  static const Color darkDisabled = Color(0xFF475569);
  
  static const Color darkAccent = Color(0xFF2563EB); 
  static const Color darkAbsent = Color(0xFF475569);
  static const Color darkKeyboardEmpty = Color(0xFF1F2937); // Use Card color for empty keys

  static Color success(bool isDark) => isDark ? darkSuccess : lightSuccess;
  static Color present(bool isDark) => isDark ? darkPresent : lightPresent;
  static Color absent(bool isDark) => isDark ? darkAbsent : lightAbsent;
  static Color emptyKey(bool isDark) => isDark ? darkKeyboardEmpty : lightKeyboardEmpty;
}

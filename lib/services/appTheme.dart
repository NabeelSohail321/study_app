// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: Color(0xFF006064),
      dividerColor: Colors.grey[300], // Light theme divider color
      colorScheme: ColorScheme.light(
        primary: Color(0xFF006064),
        secondary: Color(0xFF80DEEA),
        surface: Color(0xFFE0F7FA),
      ),
      scaffoldBackgroundColor: Color(0xFFE0F7FA),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        margin: EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: Color(0xFF80DEEA),
      dividerColor: Colors.grey[700], // Dark theme divider color
      colorScheme: ColorScheme.dark(
        primary: Color(0xFF80DEEA),
        secondary: Color(0xFF006064),
        surface: Color(0xFF121212),
      ),
      scaffoldBackgroundColor: Color(0xFF121212),
      cardTheme: CardTheme(
        color: Colors.grey[850],
        elevation: 2,
        margin: EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[800],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[700]!),
        ),
      ),
    );
  }
}
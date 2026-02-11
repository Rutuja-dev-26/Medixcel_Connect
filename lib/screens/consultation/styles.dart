import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF0B57A4);
  static const Color accent = Color(0xFF1E88E5);
  static const Color danger = Color(0xFFD9534F);
  static const Color warning = Color(0xFFF0AD4E);
  static const Color success = Color(0xFF43A047);
  static final ThemeData lightTheme = ThemeData(
    primaryColor: primary,
    scaffoldBackgroundColor: Color(0xFFF4F7FB),
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: primary,
      ),
    ),
  );
}

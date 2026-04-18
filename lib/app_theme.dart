import 'package:flutter/material.dart';

class AppTheme {
  static const bgDark = Color(0xFF0A0E21);
  static const surface = Color(0xFF1A1F36);
  static const primary = Color(0xFF6C63FF);
  static const accent = Color(0xFF00D1FF);
  static const error = Color(0xFFFF6B6B);
  static const success = Color(0xFF4ECB71);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        primaryColor: primary,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: accent,
          surface: surface,
          error: error,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgDark,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          hintStyle: const TextStyle(color: Colors.white38),
        ),
      );
}

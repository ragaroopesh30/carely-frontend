import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF6C9E82);
  static const Color background = Color(0xFFF8F5F0);
  static const Color text = Color(0xFF222222);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
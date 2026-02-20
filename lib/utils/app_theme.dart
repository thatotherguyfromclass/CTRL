import 'package:flutter/material.dart';

class AppTheme {
  //Color palette
  static const Color background = Color(0xFF0D1B2A);
  static const Color primary = Color(0xFF6C63FF);
  static const Color card = Color(0xFF1B263B);
  static const Color surface = Color(0xFF415A77);
  static const Color textPrimary = Color(0xFFE0E1DD);
  static const Color textSecondary = Color(0xFFA9B2C3);
  static const Color playIcon = Color(0xFF5DE2E7);
  static const Color premiumAccent = Color(0xFFF4C95D);

  //Light + Dark themes
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    primaryColor: primary,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: premiumAccent,
      surface: surface,
      background: background,
    ),
    cardColor: card,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: textPrimary),
      bodyMedium: TextStyle(color: textSecondary),
      titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: textPrimary),
    ),
  );
}

import 'package:flutter/material.dart';

class AppTheme {
  static const Color malaysiaBlue = Color(0xFF0033A0);
  static const Color malaysiaYellow = Color(0xFFFFD700);
  static const Color primary = Color(0xFF135BEC);
  static const Color background = Color(0xFFF5F7F8);
  static const Color darkBackground = Color(0xFF101922);

  static ThemeData lightTheme = ThemeData(
    fontFamily: 'PlusJakartaSans',
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black87),
    ),
  );
}

  import 'package:flutter/material.dart';

  final ThemeData lightTheme = ThemeData(
    primaryColor: const Color(0xFF673AB7), // Deep Purple
    hintColor: const Color(0xFFFBC02D), // Yellow
    scaffoldBackgroundColor: const Color(0xFFF3E5F5), // Light Purple (50% Deep Purple)
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF424242)), // Dark Grey
      bodyMedium: TextStyle(color: Color(0xFF424242)),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF673AB7), // Deep Purple
      textTheme: ButtonTextTheme.primary,
    ),
    appBarTheme: const AppBarTheme(
      color: Color(0xFF673AB7),// Deep Purple
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(
        color: Colors.white,
        size: 20,
      ),
    ),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF673AB7), // Deep Purple
      secondary: Color(0xFFFFEB3B), // Yellow
      error: Color(0xFFD32F2F), // Red
    ).copyWith(
      surface: Color(0xFFF3E5F5), // Amber (Accent Yellow)
    ),
  );

  final ThemeData darkTheme = ThemeData(
    primaryColor: const Color(0xFF512DA8), // Darker Deep Purple
    hintColor: const Color(0xFFFFC107), // Amber (Accent Yellow)
    scaffoldBackgroundColor: const Color(0xFF303030), // Dark Grey
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFE0E0E0)), // Light Grey
      bodyMedium: TextStyle(color: Color(0xFFE0E0E0)),
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xFF512DA8), // Darker Deep Purple
      textTheme: ButtonTextTheme.primary,
    ),
    appBarTheme: const AppBarTheme(
      color: Color(0xFF512DA8), // Darker Deep Purple
      iconTheme: IconThemeData(
        color: Colors.white,
        size: 20,
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF512DA8), // Darker Deep Purple
      secondary: Color(0xFFFFC107), // Amber (Accent Yellow)
      error: Color(0xFFD32F2F), // Red
    ).copyWith(
      surface: Color(0xFF424242), // Lighter Amber
    ),
  );

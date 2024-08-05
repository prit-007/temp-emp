import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  primaryColor: const Color(0xFF4A90E2),
  // Soft Blue
  hintColor: const Color(0xFFE74C3C),
  // Light Grey
  scaffoldBackgroundColor: const Color(0xFFF2F2F2),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFF333333)), // Dark Grey
    bodyMedium: TextStyle(color: Color(0xFF333333)),
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Color(0xFF4A90E2), // Soft Blue
    textTheme: ButtonTextTheme.primary,
  ),
  appBarTheme: const AppBarTheme(
    color: Color(0xFF4A90E2), // Soft Blue
    iconTheme: IconThemeData(
      color: Colors.white,
      size: 20,
    ),
  ),
  colorScheme: const ColorScheme.light(
    primary: Color(0xFF4A90E2), // Soft Blue
    secondary: Color(0xFFA569BD), // Light Purple
    error: Color(0xFFE74C3C), // Subtle Red
  ).copyWith(surface: Color(0xFFF2F2F2)),
);

final ThemeData darkTheme = ThemeData(
  primaryColor: const Color(0xFF4A90E2), // Soft Blue
  hintColor: const Color(0xFFE74C3C), // Subtle Red
  scaffoldBackgroundColor: const Color(0xFF1C1C1C), // Very Dark Grey
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFFE0E0E0)), // Light Grey
    bodyMedium: TextStyle(color: Color(0xFFE0E0E0)),
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Color(0xFF4A90E2), // Soft Blue
    textTheme: ButtonTextTheme.primary,
  ),
  appBarTheme: const AppBarTheme(
    color: Color(0xFF4A90E2), // Soft Blue
    iconTheme: IconThemeData(
      color: Colors.white,
      size: 20,
    ),
  ),
  colorScheme: const ColorScheme.dark(
    primary: Color(0xFF4A90E2), // Soft Blue
    secondary: Color(0xFFA569BD), // Light Purple
    error: Color(0xFFE74C3C), // Subtle Red
  ).copyWith(surface: Color(0xFF1C1C1C)),
);

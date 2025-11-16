import 'package:flutter/material.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Color(0xFFBBDEFB), // Light blue background
  colorScheme: ColorScheme.light(
    primary: Color(0xFF2196F3), // Blue primary
    onPrimary: Colors.white,
    secondary: Color(0xFF1976D2), // Darker blue
    surface: Color(0xFFBBDEFB), // Light blue surface
    onSurface: Colors.black87, // Text color on light surfaces
  )
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Color(0xFF0D47A1), // Dark blue background
  colorScheme: ColorScheme.dark(
    primary: Color(0xFF1976D2), // Blue primary (dark variant)
    onPrimary: Colors.white,
    secondary: Color(0xFF90CAF9), // Light blue accent
    surface: Color(0xFF0D47A1), // Dark blue surface
    onSurface: Colors.white, // Text color on dark surfaces
  )
);
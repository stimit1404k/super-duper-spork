// lib/core/theme.dart

import 'package:flutter/material.dart';

/// A class to hold the application's theme data.
/// Centralizing the theme ensures a consistent UI and makes it easy to
/// update the app's visual style from a single location.
class AppTheme {
  /// Getter for the light theme configuration.
  static ThemeData get lightTheme {
    return ThemeData(
      // Use Material 3 design principles for modern UI components.
      useMaterial3: true,

      // Define the primary color scheme from a seed color.
      // Flutter will generate a full tonal palette from this.
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.light,
      ),

      // Customize the default AppBar theme.
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white, // For title text and icons
        elevation: 2,
        centerTitle: true,
      ),

      // Customize the default ElevatedButton theme.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Customize the default Card theme.
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      ),

      // Customize the default theme for input fields (TextFormField).
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.indigo, width: 2),
        ),
        floatingLabelStyle: const TextStyle(color: Colors.indigo),
      ),
    );
  }
}

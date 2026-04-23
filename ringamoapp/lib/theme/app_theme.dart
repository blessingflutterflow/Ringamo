import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color primary = Color(0xFF26E38E);
  static const Color backgroundLight = Color(0xFFF7FCFA);
  static const Color backgroundDark = Color(0xFF11211A);
  static const Color textLight = Color(0xFF0E1B15);
  static const Color textDark = Colors.white;
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1A2E25);
  
  static const Color danger = Color(0xFFFE3F3F);

  // Light Theme
  static ThemeData get light {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: primary,
        surface: surfaceLight,
        error: danger,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: textLight,
        displayColor: textLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundLight,
        elevation: 0,
        iconTheme: IconThemeData(color: textLight),
        titleTextStyle: TextStyle(color: textLight, fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }

  // Dark Theme
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: primary,
        surface: surfaceDark,
        error: danger,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: textDark,
        displayColor: textDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundDark,
        elevation: 0,
        iconTheme: IconThemeData(color: textDark),
        titleTextStyle: TextStyle(color: textDark, fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

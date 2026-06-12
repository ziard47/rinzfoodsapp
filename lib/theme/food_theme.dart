import 'package:flutter/material.dart';

class FoodTheme {
  // Brand Colors
  static const Color primaryColor = Color(
    0xFFD84315,
  ); // Deep Chili Orange (Spices / Grill)
  static const Color secondaryColor = Color(0xFFFFB300); // Melting Cheese Gold
  static const Color darkBackground = Color(
    0xFF120E0C,
  ); // Warm Charcoal Black (Cast Iron Pan)
  static const Color surfaceColor = Color(0xFF1E1815); // Roasted Coffee Brown
  static const Color cardColor = Color(0xFF2C221D); // Smoked Wood Brown
  static const Color accentColor = Color(
    0xFF2E7D32,
  ); // Fresh Herb Green (Leafs / Garnish)
  static const Color textPrimary = Color(0xFFF9F6F0); // Rice Cream White
  static const Color textSecondary = Color(0xFFC7B1A5); // Muted Toasted Wheat
  static const Color pendingColor = Color(0xFFE65100); // Fire Amber
  static const Color inProgressColor = Color(0xFFFF8F00); // Sizzling Orange
  static const Color completedColor = Color(0xFF2E7D32); // Delivered Green

  // Price Formatter (Sri Lankan Rupee LKR)
  static String formatLKR(double price) {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String matchFunc(Match match) => '${match[1]},';

    String parts = price.toStringAsFixed(2);
    List<String> split = parts.split('.');
    split[0] = split[0].replaceAllMapped(reg, matchFunc);
    return 'Rs. ${split.join('.')}';
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        error: Colors.redAccent,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: secondaryColor,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: secondaryColor,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: secondaryColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}

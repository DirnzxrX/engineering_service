import 'package:flutter/material.dart';

class AppTheme {
  // ==========================================
  // 1. PALET WARNA (Berdasarkan Desain UI)
  // ==========================================
  
  // Warna Utama
  static const Color primaryColor = Color(0xFF0F1E36); // Biru Navy Gelap
  static const Color accentColor = Color(0xFFE89B15);  // Kuning / Oranye
  static const Color scaffoldBackgroundColor = Color(0xFFF7F8FA); // Abu-abu sangat terang
  static const Color cardColor = Colors.white;

  // Warna Teks
  static const Color textPrimary = Color(0xFF1E1E1E);
  static const Color textSecondary = Color(0xFF7A808D);

  // Warna Status (Untuk Tag/Label)
  static const Color statusRed = Color(0xFFE53935);    // High Priority
  static const Color statusYellow = Color(0xFFFBC02D); // Medium Priority
  static const Color statusGreen = Color(0xFF43A047);  // Low / Completed
  static const Color statusPurple = Color(0xFF8E24AA); // Pending Approval
  static const Color statusBlue = Color(0xFF1E88E5);   // In Progress / New
  static const Color dividerColor = Color(0xFFEEEEEE);

  // ==========================================
  // 2. TEMA APLIKASI (ThemeData)
  // ==========================================
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: 'Inter', 
      
      // -- AppBar Theme --
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        elevation: 0.0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),

      // -- Bottom Navigation Bar Theme --
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: primaryColor,
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.white60,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400),
      ),

      // -- Button Themes --
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          elevation: 0.0,
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor, width: 1.0),
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 24.0),
        ),
      ),

      // -- Text Theme --
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontSize: 24.0, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: textPrimary, fontSize: 18.0, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary, fontSize: 16.0, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 14.0),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 13.0),
        labelSmall: TextStyle(color: textSecondary, fontSize: 11.0),
      ),
      
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: Colors.white,
        error: statusRed,
      ),
    );
  }
}
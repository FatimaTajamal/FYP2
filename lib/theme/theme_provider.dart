// lib/theme/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeProvider extends GetxController {
  // Reactive dark mode state
  final _isDarkMode = false.obs;
  bool get isDarkMode => _isDarkMode.value;

  // Your magical Cook Genie themes
  static final _lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: const Color(0xFF9D4EDD),
    scaffoldBackgroundColor: const Color(0xFFF9F2FF),
    fontFamily: GoogleFonts.playfairDisplay().fontFamily,

    colorScheme: const ColorScheme.light(
      primary: Color(0xFF9D4EDD),
      secondary: Color(0xFFB866FF),
      surface: Colors.white,
      background: Color(0xFFF9F2FF),
      error: Colors.redAccent,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Color(0xFF2D1B4E),
      iconTheme: IconThemeData(color: Color(0xFF2D1B4E)),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedItemColor: Color(0xFF9D4EDD),
      unselectedItemColor: Colors.grey,
    ),

cardTheme: CardThemeData(
  color: Colors.white.withOpacity(0.95),
  elevation: 12,
  shadowColor: const Color(0xFF9D4EDD).withOpacity(0.3),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(24),
  ),
),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF9D4EDD),
        foregroundColor: Colors.white,
        elevation: 8,
        shadowColor: const Color(0xFF9D4EDD).withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    ),
  );

  static final _darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF9D4EDD),
    scaffoldBackgroundColor: const Color(0xFF0A0415),
    fontFamily: GoogleFonts.playfairDisplay().fontFamily,

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF9D4EDD),
      secondary: Color(0xFFB866FF),
      surface: Color(0xFF1A0F2E),
      background: Color(0xFF0A0415),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.white,
      iconTheme: IconThemeData(color: Colors.white),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      selectedItemColor: Color(0xFF9D4EDD),
      unselectedItemColor: Colors.grey,
    ),

cardTheme: CardThemeData(
  color: Colors.white.withOpacity(0.08),
  elevation: 12,
  shadowColor: const Color(0xFF9D4EDD).withOpacity(0.4),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(24),
  ),
),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF9D4EDD),
        foregroundColor: Colors.white,
        elevation: 10,
        shadowColor: const Color(0xFF9D4EDD).withOpacity(0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    ),
  );

  // Current theme getter
  ThemeData get currentTheme => _isDarkMode.value ? _darkTheme : _lightTheme;
  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    _loadThemeFromPrefs();
  }

  // Load saved theme
  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDarkMode = prefs.getBool('isDarkMode') ?? false;
    _isDarkMode.value = savedDarkMode;
    update(); // Notify listeners
  }

  // Toggle theme with save
  Future<void> toggleTheme() async {
    _isDarkMode.value = !_isDarkMode.value;

    // Apply instantly
    Get.changeTheme(currentTheme);

    // Save to storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode.value);

    update(); // Optional: trigger rebuilds if needed
  }

  // Optional: set theme directly
  Future<void> setTheme(bool isDark) async {
    if (_isDarkMode.value == isDark) return;

    _isDarkMode.value = isDark;
    Get.changeTheme(currentTheme);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);

    update();
  }
}

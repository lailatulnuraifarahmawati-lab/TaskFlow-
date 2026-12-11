import 'package:flutter/material.dart';

/// Palet warna terkurasi "Coklat Rajut" bertema notebook tugas.
/// Mengikuti komposisi 60% krem linen hangat, 30% coklat rajut lembut, 10% aksen karamel.
class AppTheme {
  AppTheme._();

  // Palet Utama (Light - Knitted Brown & Warm Linen)
  static const Color espresso = Color(0xFF3B281E); // Latar gelap / ink utama
  static const Color cocoa = Color(0xFF563B2C); // Gradien / AppBar
  static const Color knitBrown = Color(0xFF6F4E37); // Warna primer coklat rajut
  static const Color caramel = Color(0xFFA67B5B); // Aksen hangat
  static const Color oat = Color(0xFFD8C3AE); // Garis batas / aksen rajutan
  static const Color linen = Color(0xFFF0E7DC); // Isian input & tag halus
  static const Color cream = Color(0xFFF7F1E8); // Latar halaman notebook
  static const Color paper = Color(0xFFFFFDF9); // Permukaan kartu

  // Teks & Status
  static const Color ink = Color(0xFF2C1E16);
  static const Color mutedInk = Color(0xFF755E4E);
  static const Color success = Color(0xFF3A7D44);
  static const Color warning = Color(0xFFC97A2B);
  static const Color danger = Color(0xFFB84038);

  // Palet Dark Mode
  static const Color darkEspressoBg = Color(0xFF1E140F);
  static const Color darkCocoaSurface = Color(0xFF2B1D16);
  static const Color darkInputFill = Color(0xFF36251C);

  // Alias kompatibilitas untuk komponen auth
  static const Color knitDarkEspresso = espresso;
  static const Color knitCocoa = cocoa;
  static const Color knitCaramel = knitBrown;
  static const Color knitWarmAmber = caramel;
  static const Color knitSand = oat;
  static const Color knitCreamPaper = cream;
  static const Color knitCreamCard = paper;
  static const Color knitInputFill = linen;
  static const Color knitTextDark = ink;
  static const Color knitTextMuted = mutedInk;

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: knitBrown,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEADBC8),
      onPrimaryContainer: espresso,
      secondary: caramel,
      onSecondary: Colors.white,
      secondaryContainer: linen,
      onSecondaryContainer: cocoa,
      surface: paper,
      onSurface: ink,
      onSurfaceVariant: mutedInk,
      surfaceContainerHighest: linen,
      outline: caramel,
      outlineVariant: oat,
      error: danger,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: cocoa,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Color(0xFFE4D5C5),
        indicatorColor: oat,
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 0.5,
        shadowColor: espresso.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE5D7C6)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: knitBrown,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cocoa,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: oat,
      onPrimary: espresso,
      primaryContainer: cocoa,
      onPrimaryContainer: cream,
      secondary: caramel,
      onSecondary: Colors.white,
      secondaryContainer: darkInputFill,
      onSecondaryContainer: oat,
      surface: darkCocoaSurface,
      onSurface: cream,
      onSurfaceVariant: Color(0xFFCBB8A6),
      surfaceContainerHighest: darkInputFill,
      outline: caramel,
      outlineVariant: Color(0xFF4F382B),
      error: Color(0xFFE57373),
      onError: darkEspressoBg,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkEspressoBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF241711),
        foregroundColor: cream,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkCocoaSurface,
        elevation: 0.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF473226)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: caramel,
        foregroundColor: Colors.white,
      ),
    );
  }
}

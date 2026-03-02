import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeMode {
  beige, // Default
  standard, // New: Standard
  pink,
  green,
  blue,
  purple,
  misty, // New: Basic Mist
  wood, // New: Wood Quiet
  night, // New: Good Night
}

enum AppFont {
  system, // System Default (San Francisco / Roboto)
  serif, // Noto Serif SC (Literary)
  handwritten, // ZCOOL XiaoWei (Cute/Personal)
  rounded, // M PLUS Rounded 1c (Soft/Modern)
}

class AppTheme {
  static final AppTheme instance = AppTheme._();
  AppTheme._();

  // --- 0. Standard (Clean/Classic) ---
  static const Color standardPrimary = Color(0xFF607D8B); // Blue Grey
  static const Color standardBackground = Color(0xFFFAFAFA); // Off White
  static const Color standardSurface = Colors.white;
  static const Color standardTextPrimary = Color(0xFF263238); // Dark Blue Grey
  static const Color standardTextSecondary = Color(0xFF78909C);

  // --- 1. Gentle Beige (Default) ---
  static const Color beigePrimary = Color(0xFF8D6E63);
  static const Color beigeBackground = Color(0xFFF9F7F2);
  static const Color beigeSurface = Colors.white;
  static const Color beigeTextPrimary = Color(0xFF5D4037);
  static const Color beigeTextSecondary = Color(0xFFA1887F);

  // --- 2. Gentle Pink ---
  static const Color pinkPrimary = Color(0xFFF48FB1); // Soft Pink
  static const Color pinkBackground = Color(0xFFFCE4EC); // Very Light Pink
  static const Color pinkSurface = Colors.white;
  static const Color pinkTextPrimary = Color(0xFF880E4F); // Dark Pink
  static const Color pinkTextSecondary = Color(0xFFF06292);

  // --- 3. Gentle Green ---
  static const Color greenPrimary = Color(0xFFA5D6A7); // Soft Green
  static const Color greenBackground = Color(0xFFE8F5E9); // Very Light Green
  static const Color greenSurface = Colors.white;
  static const Color greenTextPrimary = Color(0xFF1B5E20); // Dark Green
  static const Color greenTextSecondary = Color(0xFF66BB6A);

  // --- 4. Gentle Blue ---
  static const Color bluePrimary = Color(0xFF90CAF9); // Soft Blue
  static const Color blueBackground = Color(0xFFE3F2FD); // Very Light Blue
  static const Color blueSurface = Colors.white;
  static const Color blueTextPrimary = Color(0xFF0D47A1); // Dark Blue
  static const Color blueTextSecondary = Color(0xFF42A5F5);

  // --- 5. Gentle Purple ---
  static const Color purplePrimary = Color(0xFFCE93D8); // Soft Purple
  static const Color purpleBackground = Color(0xFFF3E5F5); // Very Light Purple
  static const Color purpleSurface = Colors.white;
  static const Color purpleTextPrimary = Color(0xFF4A148C); // Dark Purple
  static const Color purpleTextSecondary = Color(0xFFAB47BC);

  // --- 6. Basic Mist (Misty Grey) ---
  static const Color mistyPrimary =
      Color(0xFF9FA8DA); // Desaturated Periwinkle/Greyish Blue
  static const Color mistyBackground =
      Color(0xFFECEFF1); // Blue Grey Light (Mist)
  static const Color mistySurface = Color(0xFFFAFAFA); // Almost White
  static const Color mistyTextPrimary = Color(0xFF37474F); // Blue Grey Dark
  static const Color mistyTextSecondary = Color(0xFF78909C); // Blue Grey Medium

  // --- 7. Wood Quiet (原木静谧) ---
  static const Color woodPrimary = Color(0xFF8D6E63); // Brown 400
  static const Color woodBackground = Color(0xFFF4EAD5); // Warm paper/wood
  static const Color woodSurface = Color(0xFFFFF8E1); // Amber 50
  static const Color woodTextPrimary = Color(0xFF3E2723); // Brown 900
  static const Color woodTextSecondary = Color(0xFF5D4037); // Brown 700

  // --- 8. Good Night (晚安助眠) ---
  static const Color nightPrimary = Color(0xFF7986CB); // Indigo 300
  static const Color nightBackground =
      Color(0xFF1A1B26); // Deep Dark Blue/Black
  static const Color nightSurface = Color(0xFF24283B); // Slightly lighter dark
  static const Color nightTextPrimary =
      Color(0xFFA9B1D6); // Soft Blue Grey (Tokyo Night FG)
  static const Color nightTextSecondary = Color(0xFF565F89); // Muted Blue Grey

  ThemeData getTheme(AppThemeMode mode, {AppFont font = AppFont.handwritten}) {
    switch (mode) {
      case AppThemeMode.wood:
        return _buildTheme(
          primary: woodPrimary,
          background: woodBackground,
          surface: woodSurface,
          textPrimary: woodTextPrimary,
          textSecondary: woodTextSecondary,
          font: font,
        );
      case AppThemeMode.night:
        return _buildTheme(
          primary: nightPrimary,
          background: nightBackground,
          surface: nightSurface,
          textPrimary: nightTextPrimary,
          textSecondary: nightTextSecondary,
          font: font,
        );
      case AppThemeMode.misty:
        return _buildTheme(
          primary: mistyPrimary,
          background: mistyBackground,
          surface: mistySurface,
          textPrimary: mistyTextPrimary,
          textSecondary: mistyTextSecondary,
          font: font,
        );
      case AppThemeMode.pink:
        return _buildTheme(
          primary: pinkPrimary,
          background: pinkBackground,
          surface: pinkSurface,
          textPrimary: pinkTextPrimary,
          textSecondary: pinkTextSecondary,
          font: font,
        );
      case AppThemeMode.green:
        return _buildTheme(
          primary: greenPrimary,
          background: greenBackground,
          surface: greenSurface,
          textPrimary: greenTextPrimary,
          textSecondary: greenTextSecondary,
          font: font,
        );
      case AppThemeMode.blue:
        return _buildTheme(
          primary: bluePrimary,
          background: blueBackground,
          surface: blueSurface,
          textPrimary: blueTextPrimary,
          textSecondary: blueTextSecondary,
          font: font,
        );
      case AppThemeMode.purple:
        return _buildTheme(
          primary: purplePrimary,
          background: purpleBackground,
          surface: purpleSurface,
          textPrimary: purpleTextPrimary,
          textSecondary: purpleTextSecondary,
          font: font,
        );
      case AppThemeMode.standard:
        return _buildTheme(
          primary: standardPrimary,
          background: standardBackground,
          surface: standardSurface,
          textPrimary: standardTextPrimary,
          textSecondary: standardTextSecondary,
          font: font,
        );
      case AppThemeMode.beige:
      default:
        return _buildTheme(
          primary: beigePrimary,
          background: beigeBackground,
          surface: beigeSurface,
          textPrimary: beigeTextPrimary,
          textSecondary: beigeTextSecondary,
          font: font,
        );
    }
  }

  // ... (Gradient remains same)
  // Helper to get Background Gradient
  LinearGradient? getBackgroundGradient(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.standard:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFAFAFA),
            Color(0xFFF5F5F5),
          ],
        );
      case AppThemeMode.night:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A1B26), // Deep Dark Blue/Black
            Color(0xFF16161E), // Darker
          ],
        );
      case AppThemeMode.wood:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF4EAD5), // Warm Paper
            Color(0xFFEFEBE9), // Light Brown
          ],
        );
      case AppThemeMode.pink:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFCE4EC), // Very Light Pink
            Color(0xFFF8BBD0), // Light Pink
            Color(0xFFFCE4EC), // Very Light Pink
          ],
        );
      case AppThemeMode.blue:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE3F2FD), // Very Light Blue
            Color(0xFFBBDEFB), // Light Blue
          ],
        );
      case AppThemeMode.misty:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFECEFF1), // Mist Light
            Color(0xFFCFD8DC), // Mist Darker
          ],
        );
      default:
        return null; // Use solid color
    }
  }

  ThemeData _buildTheme({
    required Color primary,
    required Color background,
    required Color surface,
    required Color textPrimary,
    required Color textSecondary,
    required AppFont font,
  }) {
    // Base Text Theme
    final baseTextTheme = TextTheme(
      bodyLarge: TextStyle(color: textPrimary),
      bodyMedium: TextStyle(color: textPrimary),
      titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      labelLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
    );

    TextTheme appliedTextTheme;
    switch (font) {
      case AppFont.serif:
        appliedTextTheme = GoogleFonts.notoSerifScTextTheme(baseTextTheme);
        break;
      case AppFont.handwritten:
        appliedTextTheme = GoogleFonts.zcoolXiaoWeiTextTheme(baseTextTheme);
        break;
      case AppFont.rounded:
        appliedTextTheme = GoogleFonts.mPlusRounded1cTextTheme(baseTextTheme);
        break;
      case AppFont.system:
      default:
        appliedTextTheme = baseTextTheme;
        break;
    }

    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      // Apply card color
      cardColor: surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: textSecondary,
        surface: surface,
        background: background,
        // Ensure surface variant (often used for cards) matches
        surfaceContainer: surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primary),
        titleTextStyle: appliedTextTheme.titleLarge?.copyWith(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),
      // Apply BottomNavigationBar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary.withOpacity(0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      // Apply Card Theme
      cardTheme: CardTheme(
        color: surface,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textTheme: appliedTextTheme,
      useMaterial3: true,
    );
  }
}

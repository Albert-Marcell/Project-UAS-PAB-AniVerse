import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Palet warna autentik Crunchyroll (hitam pekat, abu gelap, aksen oranye tajam).
class AppColors {
  static const background = Color(0xFF000000);
  static const surface = Color(0xFF141519);
  static const surfaceLight = Color(0xFF1C1E24);
  static const border = Color(0xFF23252B);
  static const orange = Color(0xFFF47521);
  static const orangeSoft = Color(0xFFFF9A4D);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFA0A0A0);
  static const gold = Color(0xFFF4A821);

  // Alias kompatibilitas untuk file lama agar tetap konsisten ke tema Crunchyroll.
  static const pink = orange;
  static const pinkSoft = orangeSoft;
  static const purple = Color(0xFF2A2D36);

  static const gradient = LinearGradient(
    colors: [orange, orange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static const _sharpRadius = BorderRadius.all(Radius.circular(2));

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      brightness: Brightness.dark,
      primary: AppColors.orange,
      secondary: AppColors.orangeSoft,
      surface: AppColors.surface,
    );
    final baseTextTheme = ThemeData.dark().textTheme;
    final latoTextTheme = GoogleFonts.latoTextTheme(baseTextTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
    final latoFamily = GoogleFonts.lato().fontFamily;

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: latoFamily,
      textTheme: latoTextTheme,
      primaryTextTheme: latoTextTheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerColor: AppColors.border,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        titleTextStyle: GoogleFonts.lato(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: _sharpRadius,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: _sharpRadius,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.orange,
        labelStyle: GoogleFonts.lato(
          color: AppColors.textPrimary,
          fontSize: 12,
        ),
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: _sharpRadius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        labelStyle: GoogleFonts.lato(color: AppColors.textMuted),
        hintStyle: GoogleFonts.lato(color: AppColors.textMuted),
        prefixIconColor: AppColors.textMuted,
        border: const OutlineInputBorder(
          borderRadius: _sharpRadius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: _sharpRadius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: _sharpRadius,
          borderSide: BorderSide(color: AppColors.orange, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.black,
          elevation: 0,
          minimumSize: const Size(0, 44),
          shape: const RoundedRectangleBorder(borderRadius: _sharpRadius),
          textStyle: GoogleFonts.lato(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          minimumSize: const Size(0, 44),
          shape: const RoundedRectangleBorder(borderRadius: _sharpRadius),
          textStyle: GoogleFonts.lato(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.orange,
          shape: const RoundedRectangleBorder(borderRadius: _sharpRadius),
          textStyle: GoogleFonts.lato(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: _sharpRadius),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: _sharpRadius,
          side: BorderSide(color: AppColors.border),
        ),
        contentTextStyle: GoogleFonts.lato(color: AppColors.textPrimary),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.orange
              : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(Colors.black),
        side: const BorderSide(color: AppColors.textMuted),
        shape: const RoundedRectangleBorder(borderRadius: _sharpRadius),
      ),
    );
  }
}

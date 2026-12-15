import 'package:material_ui/material_ui.dart';

/// Design tokens and Material theme faithfully matching 7ewaratwelzamat.com.
class AppColors {
  AppColors._();

  static const Color parchmentBg = Color(0xFFDDCFB3);
  static const Color surfaceIvory = Color(0xFFFAF8F0);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color maroonHeader = Color(0xFF3E0001);
  static const Color navBrown = Color(0xFF5A4130);
  static const Color navBorder = Color(0xFF594030);
  static const Color primaryBrown = Color(0xFF755743);
  static const Color goldAccent = Color(0xFFDD9933);
  static const Color promoAmberBg = Color(0xFF8C5300);
  static const Color topbarOverlay = Color(0x4F63310B);
  static const Color textPrimary = Color(0xFF3F2E27);
  static const Color textBody = Color(0xFF2D2D2D);
  static const Color textExcerpt = Color(0xFF585043);
  static const Color textMeta = Color(0xFF81766F);
  static const Color textMuted = Color(0xFF7B7B7B);
  static const Color borderLight = Color(0xFFE8E8E8);
  static const Color tagBorder = Color(0xFFE4E4E4);
  static const Color placeholderBg = Color(0xFFE6E9ED);
  static const Color footerSocialBg = Color(0xFF292929);
  static const Color footerCopyrightBg = Color(0xFF28211C);
  static const Color footerText = Color(0xFFC5AB9B);
  static const Color youtubeRed = Color(0xFFCC181E);
  static const Color facebookBlue = Color(0xFF3B5998);
  static const Color tiktok = Color(0xFF000000);
  static const Color headingRed = Color(0xFFC62828);
}

class AppTheme {
  AppTheme._();

  static const List<String> arabicFontFallback = [
    'Cairo',
    'Noto Kufi Arabic',
    'Droid Arabic Naskh',
    'Amiri',
    'Tahoma',
    'Segoe UI',
    'Arial',
  ];

  static TextStyle headingStyle({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double height = 1.45,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  static TextStyle bodyStyle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textBody,
    double height = 1.9,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  static TextStyle metaStyle({
    double fontSize = 12,
    Color color = AppColors.textMeta,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: color,
      height: 1.4,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  static ThemeData buildTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryBrown,
      primary: AppColors.primaryBrown,
      onPrimary: Colors.white,
      secondary: AppColors.goldAccent,
      onSecondary: AppColors.maroonHeader,
      surface: AppColors.surfaceIvory,
      onSurface: AppColors.textBody,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.parchmentBg,
      dividerColor: AppColors.borderLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navBrown,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(
            color: AppColors.primaryBrown,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBrown,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Light-mode design tokens taken from 7ewaratwelzamat.com.
/// The dark equivalents live in [AppPalette.dark].
class AppColors {
  AppColors._();

  static const Color parchmentBg = Color(0xFFDDCFB3);
  static const Color surfaceIvory = Color(0xFFFAF8F0);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color maroonHeader = Color(0xFF3E0001);
  static const Color navBrown = Color(0xFF5A4130);
  static const Color navBorder = Color(0xFF594030);
  static const Color primaryBrown = Color(0xFF755743);
  static const Color accent = Color(0xFF755743);
  static const Color goldAccent = Color(0xFFDD9933);
  static const Color promoAmberBg = Color(0xFF8C5300);
  static const Color amberText = Color(0xFF8C5300);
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

  static const Color headerGradStart = Color(0xFF4A0304);
  static const Color headerGradEnd = Color(0xFF2B0001);
  static const Color promoBannerStart = Color(0xFF9E6100);
  static const Color promoBannerEnd = Color(0xFF6B3E00);
  static const Color promoCardStart = Color(0xFFF6F1E3);
  static const Color promoCardMid = Color(0xFFFFFFFF);
  static const Color promoCardEnd = Color(0xFFF4ECDA);
  static const Color imagePhFlat = Color(0xFF8C9298);
  static const Color imagePhTop = Color(0xFFD5D9DE);
  static const Color imagePhBottom = Color(0xFF6B6F74);
  static const Color overlayPhFlat = Color(0xFF9EA4AB);
  static const Color overlayPhTop = Color(0xFFE6E9ED);
  static const Color overlayPhBottom = Color(0xFF7B8086);
}

/// Runtime colour palette handed down through the widget tree via [ThemeData.extensions].
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.parchmentBg,
    required this.surfaceIvory,
    required this.cardWhite,
    required this.maroonHeader,
    required this.navBrown,
    required this.navBorder,
    required this.primaryBrown,
    required this.accent,
    required this.goldAccent,
    required this.promoAmberBg,
    required this.amberText,
    required this.topbarOverlay,
    required this.textPrimary,
    required this.textBody,
    required this.textExcerpt,
    required this.textMeta,
    required this.textMuted,
    required this.borderLight,
    required this.tagBorder,
    required this.placeholderBg,
    required this.footerSocialBg,
    required this.footerCopyrightBg,
    required this.footerText,
    required this.youtubeRed,
    required this.facebookBlue,
    required this.tiktok,
    required this.headingRed,
    required this.headerGradStart,
    required this.headerGradEnd,
    required this.promoBannerStart,
    required this.promoBannerEnd,
    required this.promoCardStart,
    required this.promoCardMid,
    required this.promoCardEnd,
    required this.imagePhFlat,
    required this.imagePhTop,
    required this.imagePhBottom,
    required this.overlayPhFlat,
    required this.overlayPhTop,
    required this.overlayPhBottom,
  });

  final bool isDark;
  final Color parchmentBg;
  final Color surfaceIvory;
  final Color cardWhite;
  final Color maroonHeader;
  final Color navBrown;
  final Color navBorder;
  final Color primaryBrown;
  final Color accent;
  final Color goldAccent;
  final Color promoAmberBg;
  final Color amberText;
  final Color topbarOverlay;
  final Color textPrimary;
  final Color textBody;
  final Color textExcerpt;
  final Color textMeta;
  final Color textMuted;
  final Color borderLight;
  final Color tagBorder;
  final Color placeholderBg;
  final Color footerSocialBg;
  final Color footerCopyrightBg;
  final Color footerText;
  final Color youtubeRed;
  final Color facebookBlue;
  final Color tiktok;
  final Color headingRed;
  final Color headerGradStart;
  final Color headerGradEnd;
  final Color promoBannerStart;
  final Color promoBannerEnd;
  final Color promoCardStart;
  final Color promoCardMid;
  final Color promoCardEnd;
  final Color imagePhFlat;
  final Color imagePhTop;
  final Color imagePhBottom;
  final Color overlayPhFlat;
  final Color overlayPhTop;
  final Color overlayPhBottom;

  /// Exact light palette (identical to the original site colours).
  static const AppPalette light = AppPalette(
    isDark: false,
    parchmentBg: AppColors.parchmentBg,
    surfaceIvory: AppColors.surfaceIvory,
    cardWhite: AppColors.cardWhite,
    maroonHeader: AppColors.maroonHeader,
    navBrown: AppColors.navBrown,
    navBorder: AppColors.navBorder,
    primaryBrown: AppColors.primaryBrown,
    accent: AppColors.accent,
    goldAccent: AppColors.goldAccent,
    promoAmberBg: AppColors.promoAmberBg,
    amberText: AppColors.amberText,
    topbarOverlay: AppColors.topbarOverlay,
    textPrimary: AppColors.textPrimary,
    textBody: AppColors.textBody,
    textExcerpt: AppColors.textExcerpt,
    textMeta: AppColors.textMeta,
    textMuted: AppColors.textMuted,
    borderLight: AppColors.borderLight,
    tagBorder: AppColors.tagBorder,
    placeholderBg: AppColors.placeholderBg,
    footerSocialBg: AppColors.footerSocialBg,
    footerCopyrightBg: AppColors.footerCopyrightBg,
    footerText: AppColors.footerText,
    youtubeRed: AppColors.youtubeRed,
    facebookBlue: AppColors.facebookBlue,
    tiktok: AppColors.tiktok,
    headingRed: AppColors.headingRed,
    headerGradStart: AppColors.headerGradStart,
    headerGradEnd: AppColors.headerGradEnd,
    promoBannerStart: AppColors.promoBannerStart,
    promoBannerEnd: AppColors.promoBannerEnd,
    promoCardStart: AppColors.promoCardStart,
    promoCardMid: AppColors.promoCardMid,
    promoCardEnd: AppColors.promoCardEnd,
    imagePhFlat: AppColors.imagePhFlat,
    imagePhTop: AppColors.imagePhTop,
    imagePhBottom: AppColors.imagePhBottom,
    overlayPhFlat: AppColors.overlayPhFlat,
    overlayPhTop: AppColors.overlayPhTop,
    overlayPhBottom: AppColors.overlayPhBottom,
  );

  /// Warm espresso-and-gold dark palette that keeps the site's identity.
  static const AppPalette dark = AppPalette(
    isDark: true,
    parchmentBg: Color(0xFF0E0B09),
    surfaceIvory: Color(0xFF17130F),
    cardWhite: Color(0xFF221C17),
    maroonHeader: Color(0xFF2E0708),
    navBrown: Color(0xFF2F231C),
    navBorder: Color(0xFF3F2F25),
    primaryBrown: Color(0xFF7A5741),
    accent: Color(0xFFCE9A6A),
    goldAccent: Color(0xFFE3A94E),
    promoAmberBg: Color(0xFF8C5300),
    amberText: Color(0xFFE9B25E),
    topbarOverlay: AppColors.topbarOverlay,
    textPrimary: Color(0xFFF2E9DC),
    textBody: Color(0xFFE6DED2),
    textExcerpt: Color(0xFFC9BFB1),
    textMeta: Color(0xFFB3A594),
    textMuted: Color(0xFF9C9184),
    borderLight: Color(0xFF3A2F26),
    tagBorder: Color(0xFF44382E),
    placeholderBg: Color(0xFF2E2822),
    footerSocialBg: Color(0xFF1E1E1E),
    footerCopyrightBg: Color(0xFF1B1511),
    footerText: Color(0xFFC5AB9B),
    youtubeRed: Color(0xFFCC181E),
    facebookBlue: Color(0xFF3B5998),
    tiktok: Color(0xFF000000),
    headingRed: Color(0xFFEA6A63),
    headerGradStart: Color(0xFF3E080A),
    headerGradEnd: Color(0xFF1E0405),
    promoBannerStart: Color(0xFFB4761F),
    promoBannerEnd: Color(0xFF3A2000),
    promoCardStart: Color(0xFF261E18),
    promoCardMid: Color(0xFF2E251E),
    promoCardEnd: Color(0xFF221A15),
    imagePhFlat: Color(0xFF4A5057),
    imagePhTop: Color(0xFF3B4148),
    imagePhBottom: Color(0xFF23272B),
    overlayPhFlat: Color(0xFF4F565E),
    overlayPhTop: Color(0xFF3D434A),
    overlayPhBottom: Color(0xFF262B30),
  );

  /// Returns the active palette for [context], falling back to the light one.
  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
  }

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette || identical(this, other)) return this;
    if (t == 0.0) return this;
    if (t == 1.0) return other;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      parchmentBg: c(parchmentBg, other.parchmentBg),
      surfaceIvory: c(surfaceIvory, other.surfaceIvory),
      cardWhite: c(cardWhite, other.cardWhite),
      maroonHeader: c(maroonHeader, other.maroonHeader),
      navBrown: c(navBrown, other.navBrown),
      navBorder: c(navBorder, other.navBorder),
      primaryBrown: c(primaryBrown, other.primaryBrown),
      accent: c(accent, other.accent),
      goldAccent: c(goldAccent, other.goldAccent),
      promoAmberBg: c(promoAmberBg, other.promoAmberBg),
      amberText: c(amberText, other.amberText),
      topbarOverlay: c(topbarOverlay, other.topbarOverlay),
      textPrimary: c(textPrimary, other.textPrimary),
      textBody: c(textBody, other.textBody),
      textExcerpt: c(textExcerpt, other.textExcerpt),
      textMeta: c(textMeta, other.textMeta),
      textMuted: c(textMuted, other.textMuted),
      borderLight: c(borderLight, other.borderLight),
      tagBorder: c(tagBorder, other.tagBorder),
      placeholderBg: c(placeholderBg, other.placeholderBg),
      footerSocialBg: c(footerSocialBg, other.footerSocialBg),
      footerCopyrightBg: c(footerCopyrightBg, other.footerCopyrightBg),
      footerText: c(footerText, other.footerText),
      youtubeRed: c(youtubeRed, other.youtubeRed),
      facebookBlue: c(facebookBlue, other.facebookBlue),
      tiktok: c(tiktok, other.tiktok),
      headingRed: c(headingRed, other.headingRed),
      headerGradStart: c(headerGradStart, other.headerGradStart),
      headerGradEnd: c(headerGradEnd, other.headerGradEnd),
      promoBannerStart: c(promoBannerStart, other.promoBannerStart),
      promoBannerEnd: c(promoBannerEnd, other.promoBannerEnd),
      promoCardStart: c(promoCardStart, other.promoCardStart),
      promoCardMid: c(promoCardMid, other.promoCardMid),
      promoCardEnd: c(promoCardEnd, other.promoCardEnd),
      imagePhFlat: c(imagePhFlat, other.imagePhFlat),
      imagePhTop: c(imagePhTop, other.imagePhTop),
      imagePhBottom: c(imagePhBottom, other.imagePhBottom),
      overlayPhFlat: c(overlayPhFlat, other.overlayPhFlat),
      overlayPhTop: c(overlayPhTop, other.overlayPhTop),
      overlayPhBottom: c(overlayPhBottom, other.overlayPhBottom),
    );
  }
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

  static AppPalette paletteOf(BuildContext context) => AppPalette.of(context);

  static TextStyle headingStyle(
    AppPalette palette, {
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double height = 1.45,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? palette.textPrimary,
      height: height,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  static TextStyle bodyStyle(
    AppPalette palette, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double height = 1.9,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? palette.textBody,
      height: height,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  static TextStyle metaStyle(
    AppPalette palette, {
    double fontSize = 12,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: color ?? palette.textMeta,
      height: 1.4,
      fontFamilyFallback: arabicFontFallback,
    );
  }

  /// Colours pulled from HTML (WordPress posts) may be dark; in dark mode lift
  /// them so article text stays readable on the dark card.
  static Color adaptContentColor(Color color, AppPalette palette) {
    if (!palette.isDark) return color;
    if (color.computeLuminance() >= 0.38) return color;
    return Color.lerp(color, const Color(0xFFFFF1E1), 0.62) ?? color;
  }

  static final ThemeData lightTheme = _build(
    AppPalette.light,
    Brightness.light,
  );
  static final ThemeData darkTheme = _build(AppPalette.dark, Brightness.dark);

  static ThemeData buildTheme() => lightTheme;

  static ThemeData buildDarkTheme() => darkTheme;

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primaryBrown,
      brightness: brightness,
      primary: palette.isDark ? palette.accent : palette.primaryBrown,
      onPrimary: palette.isDark ? const Color(0xFF2A1B10) : Colors.white,
      secondary: palette.goldAccent,
      onSecondary: palette.maroonHeader,
      surface: palette.surfaceIvory,
      onSurface: palette.textBody,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [palette],
      scaffoldBackgroundColor: palette.surfaceIvory,
      dividerColor: palette.borderLight,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.navBrown,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.cardWhite,
        hintStyle: TextStyle(color: palette.textMeta),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(animationDuration: Duration.zero),
      ),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(animationDuration: Duration.zero),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          animationDuration: Duration.zero,
          backgroundColor: palette.primaryBrown,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          animationDuration: Duration.zero,
          foregroundColor: palette.accent,
          side: BorderSide(color: palette.accent.withValues(alpha: 0.45)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cardWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}

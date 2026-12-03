import 'package:flutter/material.dart';

class AppPalette {
  // Original My Buz Brand Palette (Aurora Teal + Deep Sapphire)
  static const Color crimson = Color(0xFF0D9488); // Primary Teal-Emerald action
  static const Color crimsonBright = Color(0xFF2DD4BF);
  static const Color indigo = Color(0xFF0F3D75); // Deep Sapphire
  static const Color cobalt = Color(0xFF1D4ED8);
  static const Color cobaltLight = Color(0xFF60A5FA);

  // Semantic
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldLight = Color(0xFF34D399);
  static const Color amber = Color(0xFFD97706);
  static const Color amberLight = Color(0xFFFBBF24);
  static const Color violet = Color(0xFF6D28D9);
  static const Color violetLight = Color(0xFFA78BFA);
  static const Color rose = Color(0xFFE11D48);
  static const Color sky = Color(0xFF0284C7);

  // Sidebar Executive Dark Surface (distinctive My Buz look)
  static const Color sidebarBg = Color(0xFF0A1224);
  static const Color sidebarSurface = Color(0xFF131E36);
  static const Color sidebarBorder = Color(0xFF1E2D4A);

  // Light Surfaces
  static const Color lightBg = Color(0xFFF1F5F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMuted = Color(0xFF64748B);

  // Dark Surfaces
  static const Color darkBg = Color(0xFF060A14);
  static const Color darkSurface = Color(0xFF0E1629);
  static const Color darkSurfaceAlt = Color(0xFF182238);
  static const Color darkBorder = Color(0xFF26334D);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkMuted = Color(0xFF94A3B8);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) => isDark(context) ? darkBg : lightBg;
  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;
  static Color surfaceAlt(BuildContext context) =>
      isDark(context) ? darkSurfaceAlt : lightSurfaceAlt;
  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;
  static Color text(BuildContext context) =>
      isDark(context) ? darkText : lightText;
  static Color muted(BuildContext context) =>
      isDark(context) ? darkMuted : lightMuted;
  static Color primaryAccent(BuildContext context) =>
      isDark(context) ? cobaltLight : indigo;
  static Color brandRed(BuildContext context) =>
      isDark(context) ? crimsonBright : crimson;
  static Color positive(BuildContext context) =>
      isDark(context) ? emeraldLight : emerald;
  static Color warning(BuildContext context) =>
      isDark(context) ? amberLight : amber;
}

class AppTheme {
  static TextStyle tabular(TextStyle base) => base.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'NotoSans',
      fontFamilyFallback: const ['NotoSansTelugu'],
      scaffoldBackgroundColor: AppPalette.lightBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.indigo,
        primary: AppPalette.indigo,
        secondary: AppPalette.crimson,
        surface: AppPalette.lightSurface,
        brightness: Brightness.light,
      ),
    );
    return base.copyWith(
      cardTheme: CardThemeData(
        color: AppPalette.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.lightBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.lightBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.lightSurfaceAlt,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppPalette.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppPalette.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppPalette.crimson, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.crimson,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13.5, fontFamily: 'NotoSans'),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.indigo,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13.5, fontFamily: 'NotoSans'),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.lightText,
          side: const BorderSide(color: AppPalette.lightBorder),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13, fontFamily: 'NotoSans'),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.lightSurfaceAlt,
        selectedColor: AppPalette.crimson.withValues(alpha: 0.14),
        side: const BorderSide(color: AppPalette.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(fontSize: 12.5, fontFamily: 'NotoSans'),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'NotoSans',
      fontFamilyFallback: const ['NotoSansTelugu'],
      scaffoldBackgroundColor: AppPalette.darkBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.crimsonBright,
        primary: AppPalette.cobaltLight,
        secondary: AppPalette.crimsonBright,
        surface: AppPalette.darkSurface,
        brightness: Brightness.dark,
      ),
    );
    return base.copyWith(
      cardTheme: CardThemeData(
        color: AppPalette.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.darkBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.darkBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.darkSurfaceAlt,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppPalette.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppPalette.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppPalette.crimsonBright, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.crimson,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13.5, fontFamily: 'NotoSans'),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.cobalt,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13.5, fontFamily: 'NotoSans'),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.darkText,
          side: const BorderSide(color: AppPalette.darkBorder),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13, fontFamily: 'NotoSans'),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.darkSurfaceAlt,
        selectedColor: AppPalette.crimsonBright.withValues(alpha: 0.2),
        side: const BorderSide(color: AppPalette.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(fontSize: 12.5, fontFamily: 'NotoSans'),
      ),
    );
  }
}

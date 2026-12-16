import 'package:flutter/material.dart';

class AppPalette {
  // My Buz Executive Brand Palette (Midnight Sapphire • Luminous Jade-Teal • Champagne Gold)
  static const Color crimson = Color(0xFF0A847A); // Primary Jade-Teal action
  static const Color crimsonBright = Color(0xFF2EE6C5); // Luminous Aqua-Mint (dark)
  static const Color indigo = Color(0xFF0B2C54); // Imperial Midnight Sapphire
  static const Color cobalt = Color(0xFF1D4FB8); // Royal Sapphire Blue
  static const Color cobaltLight = Color(0xFF68A5FF); // Glacier Sapphire (dark)

  // Luxury Accent Trim (Champagne Gold)
  static const Color gold = Color(0xFFB8862D);
  static const Color goldLight = Color(0xFFE7C472);

  // Harmonized Jewel Semantic Tokens
  static const Color emerald = Color(0xFF047857);
  static const Color emeraldLight = Color(0xFF34D399);
  static const Color amber = Color(0xFFB4690E);
  static const Color amberLight = Color(0xFFF5C451);
  static const Color violet = Color(0xFF5B34B8);
  static const Color violetLight = Color(0xFFB39DFF);
  static const Color rose = Color(0xFFBE123C);
  static const Color sky = Color(0xFF0369A1);

  // Sidebar Obsidian-Sapphire Velvet Surfaces
  static const Color sidebarBg = Color(0xFF060F1E);
  static const Color sidebarBgBottom = Color(0xFF0C1E38);
  static const Color sidebarSurface = Color(0xFF102038);
  static const Color sidebarBorder = Color(0xFF1E3354);

  // Light Surfaces (Warm Pearl & Elevated Porcelain)
  static const Color lightBg = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEDF1F7);
  static const Color lightBorder = Color(0xFFDCE3EE);
  static const Color lightText = Color(0xFF0B1628);
  static const Color lightMuted = Color(0xFF55657E);

  // Dark Surfaces (Obsidian Velvet & Deep Slate-Sapphire)
  static const Color darkBg = Color(0xFF060B16);
  static const Color darkSurface = Color(0xFF0D1628);
  static const Color darkSurfaceAlt = Color(0xFF15223C);
  static const Color darkBorder = Color(0xFF233556);
  static const Color darkText = Color(0xFFF4F7FC);
  static const Color darkMuted = Color(0xFF93A5C1);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF071121),
      Color(0xFF0C2D57),
      Color(0xFF0A847A),
    ],
  );

  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      sidebarBg,
      sidebarBgBottom,
    ],
  );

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
  static Color goldAccent(BuildContext context) =>
      isDark(context) ? goldLight : gold;
  static Color positive(BuildContext context) =>
      isDark(context) ? emeraldLight : emerald;
  static Color warning(BuildContext context) =>
      isDark(context) ? amberLight : amber;

  static List<BoxShadow> cardShadow(BuildContext context) => [
        BoxShadow(
          color: (isDark(context) ? Colors.black : indigo)
              .withValues(alpha: isDark(context) ? 0.32 : 0.055),
          blurRadius: isDark(context) ? 20 : 18,
          offset: const Offset(0, 6),
        ),
      ];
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
        tertiary: AppPalette.gold,
        surface: AppPalette.lightSurface,
        onSurface: AppPalette.lightText,
        brightness: Brightness.light,
      ),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.lightSurface,
        foregroundColor: AppPalette.lightText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.lightBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppPalette.lightBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppPalette.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppPalette.crimson.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontFamily: 'NotoSans',
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? AppPalette.indigo : AppPalette.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppPalette.crimson : AppPalette.lightMuted,
            size: 22,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppPalette.lightSurface,
        indicatorColor: AppPalette.crimson.withValues(alpha: 0.14),
        selectedIconTheme: const IconThemeData(color: AppPalette.crimson),
        unselectedIconTheme:
            const IconThemeData(color: AppPalette.lightMuted),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppPalette.indigo,
          fontFamily: 'NotoSans',
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: AppPalette.lightMuted,
          fontFamily: 'NotoSans',
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppPalette.indigo,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.white
                : AppPalette.lightMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppPalette.crimson
                : AppPalette.lightSurfaceAlt),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppPalette.crimson,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
          borderSide: const BorderSide(color: AppPalette.crimson, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.crimson,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: AppPalette.crimson.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 13.5, fontFamily: 'NotoSans'),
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
              fontWeight: FontWeight.w700, fontSize: 13.5, fontFamily: 'NotoSans'),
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppPalette.indigo,
          textStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 13, fontFamily: 'NotoSans'),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.lightSurfaceAlt,
        selectedColor: AppPalette.crimson.withValues(alpha: 0.14),
        checkmarkColor: AppPalette.crimson,
        side: const BorderSide(color: AppPalette.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w600,
          color: AppPalette.lightText,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w700,
          color: AppPalette.indigo,
        ),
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
        tertiary: AppPalette.goldLight,
        surface: AppPalette.darkSurface,
        onSurface: AppPalette.darkText,
        brightness: Brightness.dark,
      ),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.darkSurface,
        foregroundColor: AppPalette.darkText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.darkSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.darkBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppPalette.darkBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppPalette.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppPalette.crimsonBright.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontFamily: 'NotoSans',
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color:
                selected ? AppPalette.crimsonBright : AppPalette.darkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color:
                selected ? AppPalette.crimsonBright : AppPalette.darkMuted,
            size: 22,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppPalette.darkSurface,
        indicatorColor: AppPalette.crimsonBright.withValues(alpha: 0.18),
        selectedIconTheme:
            const IconThemeData(color: AppPalette.crimsonBright),
        unselectedIconTheme: const IconThemeData(color: AppPalette.darkMuted),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: AppPalette.crimsonBright,
          fontFamily: 'NotoSans',
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: AppPalette.darkMuted,
          fontFamily: 'NotoSans',
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppPalette.darkSurfaceAlt,
        contentTextStyle: const TextStyle(
          color: AppPalette.darkText,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppPalette.darkBorder),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppPalette.sidebarBg
                : AppPalette.darkMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppPalette.crimsonBright
                : AppPalette.darkSurfaceAlt),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppPalette.crimson,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              const BorderSide(color: AppPalette.crimsonBright, width: 1.6),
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
              fontWeight: FontWeight.w700, fontSize: 13.5, fontFamily: 'NotoSans'),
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
              fontWeight: FontWeight.w700, fontSize: 13.5, fontFamily: 'NotoSans'),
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppPalette.crimsonBright,
          textStyle: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 13, fontFamily: 'NotoSans'),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.darkSurfaceAlt,
        selectedColor: AppPalette.crimsonBright.withValues(alpha: 0.2),
        checkmarkColor: AppPalette.crimsonBright,
        side: const BorderSide(color: AppPalette.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w600,
          color: AppPalette.darkText,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontFamily: 'NotoSans',
          fontWeight: FontWeight.w700,
          color: AppPalette.crimsonBright,
        ),
      ),
    );
  }
}

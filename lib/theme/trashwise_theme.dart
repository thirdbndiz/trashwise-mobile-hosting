import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubits/theme_cubit.dart';
export '../cubits/theme_cubit.dart';

class TrashWisePalette {
  static const blue = Color(0xFF1677FF);
  static const navy = Color(0xFF0C2947);

  static bool dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color page(BuildContext context) =>
      dark(context) ? const Color(0xFF0B1320) : const Color(0xFFF8FCFF);

  static Color surface(BuildContext context) =>
      dark(context) ? const Color(0xFF18263A) : Colors.white;

  static Color ink(BuildContext context) =>
      dark(context) ? const Color(0xFFF1F6FD) : navy;

  static Color muted(BuildContext context) =>
      dark(context) ? const Color(0xFFABBBD0) : const Color(0xFF7186A6);

  static Color pale(BuildContext context) =>
      dark(context) ? const Color(0xFF213957) : const Color(0xFFDEF2FF);
}

/// Warna halaman yang mengikuti tema aktif TANPA butuh BuildContext.
/// Dipakai di halaman fitur (TrashPedia, ReMarket, TitikWise, Warta,
/// Laporan Warga, AI Scanner) supaya ikut berubah saat mode gelap aktif.
class TW {
  TW._();

  static bool get dark {
    final mode = ThemeCubit.instance.state;
    if (mode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return mode == ThemeMode.dark;
  }

  /// Latar halaman.
  static Color get page => dark ? const Color(0xFF0B1320) : const Color(0xFFF5F9FF);

  /// Latar kartu / panel.
  static Color get surface => dark ? const Color(0xFF18263A) : Colors.white;

  /// Latar lembut (chip, kotak info, ikon).
  static Color get pale => dark ? const Color(0xFF213957) : const Color(0xFFEAF3FF);

  /// Teks utama.
  static Color get ink => dark ? const Color(0xFFF1F6FD) : TrashWisePalette.navy;

  /// Teks sekunder.
  static Color get muted => dark ? const Color(0xFFABBBD0) : const Color(0xFF7186A6);

  /// Garis tepi & pemisah.
  static Color get line => dark ? const Color(0xFF2A3C55) : const Color(0xFFE3ECF7);
}

ThemeData buildTrashWiseTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final seed = ColorScheme.fromSeed(
    seedColor: TrashWisePalette.blue,
    brightness: brightness,
    surface: isDark ? const Color(0xFF18263A) : Colors.white,
  );
  final base = isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
  final type = GoogleFonts.nunitoSansTextTheme(base.textTheme);
  TextStyle? heading(TextStyle? input) => GoogleFonts.plusJakartaSans(
        textStyle: input,
        fontWeight: FontWeight.w700,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: seed,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF0B1320) : const Color(0xFFF8FCFF),
    fontFamily: GoogleFonts.nunitoSans().fontFamily,
    textTheme: type.copyWith(
      displayLarge: heading(type.displayLarge),
      displayMedium: heading(type.displayMedium),
      headlineLarge: heading(type.headlineLarge),
      headlineMedium: heading(type.headlineMedium),
      titleLarge: heading(type.titleLarge),
      titleMedium: heading(type.titleMedium),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? const Color(0xFF0B1320) : const Color(0xFFF8FCFF),
      foregroundColor: isDark ? const Color(0xFFF1F6FD) : TrashWisePalette.navy,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF223249) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    cardTheme: CardThemeData(
      color: isDark ? const Color(0xFF18263A) : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? const Color(0xFF18263A) : Colors.white,
      indicatorColor: isDark ? const Color(0xFF304A69) : const Color(0xFFDEF2FF),
    ),
    dividerTheme: DividerThemeData(
      color: isDark ? const Color(0xFF2B3D53) : const Color(0xFFEDF0F4),
      thickness: 1,
    ),
  );
}

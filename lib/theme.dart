import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Palet "LUNGSURAN" — hitam arang + lime elektrik, vibe streetwear/editorial
// ---------------------------------------------------------------------------
const kInk = Color(0xFF0E0E10);
const kAccent = Color(0xFFC8F53F);
const kAccentDark = Color(0xFF9CCB1D);
const kSand = Color(0xFFF2F2EF);
const kMuted = Color(0xFF77767A);
const kPaper = Color(0xFFFFFFFF);
const kViolet = Color(0xFF6C5CE7);
const kOrange = Color(0xFFFF6B35);
const kPrice = Color(0xFF4E7A00);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kAccent,
    brightness: Brightness.light,
  ).copyWith(
    primary: kInk,
    onPrimary: kAccent,
    secondary: kAccent,
    onSecondary: kInk,
    surface: kPaper,
    onSurface: kInk,
    tertiary: kViolet,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kPaper,
    appBarTheme: const AppBarTheme(
      backgroundColor: kPaper,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: kInk,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kSand,
      hintStyle: const TextStyle(color: kMuted, fontSize: 14),
      labelStyle: const TextStyle(color: kMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kInk, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: kInk,
        foregroundColor: kAccent,
        textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: kInk,
        side: const BorderSide(color: kInk, width: 1.4),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kInk,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: kSand,
      selectedColor: kInk,
      side: BorderSide.none,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kInk),
      secondaryLabelStyle:
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kAccent),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: kPaper,
      elevation: 0,
      height: 68,
      indicatorColor: kAccent,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight:
              states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? kInk : kMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? kInk : kMuted,
          size: 22,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: kSand, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: kInk,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

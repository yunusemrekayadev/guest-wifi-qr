import 'package:flutter/material.dart';

ThemeData wifiTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff364cc7),
    brightness: brightness,
    primary: dark ? const Color(0xffbac6ff) : const Color(0xff3449bf),
    surface: dark ? const Color(0xff121623) : const Color(0xfff3f5fc),
    primaryContainer: dark ? const Color(0xff273365) : const Color(0xffe0e6ff),
    onPrimaryContainer: dark
        ? const Color(0xffe0e6ff)
        : const Color(0xff162864),
  );
  return ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(backgroundColor: colors.surface),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xff1b2132) : Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}

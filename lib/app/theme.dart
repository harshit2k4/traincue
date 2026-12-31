import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF151D19);
  static const onAccent = Color(0xFF05261A);

  /// The dark feature card, lifted slightly in dark mode so it stays visible.
  static Color feature(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFF22332A) : ink;

  static Color late(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFFFCB52)
          : const Color(0xFF9A6500);
}

ThemeData buildTheme(Brightness brightness, Color accent) {
  final dark = brightness == Brightness.dark;
  final background = Color(dark ? 0xFF0C1210 : 0xFFF1F4F0);
  final card = Color(dark ? 0xFF18211D : 0xFFFFFFFF);
  final text = Color(dark ? 0xFFEDF3EF : 0xFF0D1A14);
  final muted = Color(dark ? 0xFF8F9D95 : 0xFF6B756F);
  final scheme =
      ColorScheme.fromSeed(seedColor: accent, brightness: brightness).copyWith(
    primary: accent,
    onPrimary: AppColors.onAccent,
    secondaryContainer: accent.withValues(alpha: 0.22),
    onSecondaryContainer: text,
    primaryContainer: accent.withValues(alpha: 0.18),
    onPrimaryContainer: text,
    surface: background,
    onSurface: text,
    onSurfaceVariant: muted,
    surfaceContainerLow: card,
    surfaceContainerHigh: card,
  );
  final radius = BorderRadius.circular(16);
  return ThemeData(
    fontFamily: 'Inter',
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle:
          TextStyle(fontFamily: 'Inter', color: text, fontSize: 17, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: radius, borderSide: BorderSide(color: accent, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
  );
}

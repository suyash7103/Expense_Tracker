import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LedgerColors {
  static const bg = Color(0xFF0A0E12);
  static const elevated = Color(0xFF121820);
  static const ink = Color(0xFFF2EEE6);
  static const muted = Color(0xFF8B949E);
  static const amber = Color(0xFFE8A54B);
  static const mint = Color(0xFF2DD4A8);
  static const danger = Color(0xFFF07178);
  static const line = Color(0x14FFFFFF);
}

ThemeData buildLedgerTheme() {
  const scheme = ColorScheme.dark(
    surface: LedgerColors.bg,
    primary: LedgerColors.amber,
    secondary: LedgerColors.mint,
    onPrimary: Color(0xFF1A1208),
    onSurface: LedgerColors.ink,
    error: LedgerColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: LedgerColors.bg,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: LedgerColors.ink,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LedgerColors.bg.withValues(alpha: 0.94),
      indicatorColor: LedgerColors.amber.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final active = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? LedgerColors.ink : LedgerColors.muted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.black.withValues(alpha: 0.28),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LedgerColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LedgerColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: LedgerColors.amber),
      ),
      labelStyle: const TextStyle(color: LedgerColors.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: LedgerColors.amber,
        foregroundColor: const Color(0xFF1A1208),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: LedgerColors.ink,
        side: const BorderSide(color: LedgerColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: LedgerColors.amber,
      ),
    ),
    cardTheme: CardThemeData(
      color: LedgerColors.elevated.withValues(alpha: 0.92),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: LedgerColors.line),
      ),
    ),
    dividerColor: LedgerColors.line,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LedgerColors.elevated,
      contentTextStyle: const TextStyle(color: LedgerColors.ink),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

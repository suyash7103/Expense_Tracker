import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Premium charcoal Ledger palette — warm brass + soft teal, no purple glow.
class LedgerColors {
  static const voidBlack = Color(0xFF050607);
  static const bg = Color(0xFF0A0C0F);
  static const surface = Color(0xFF12151A);
  static const elevated = Color(0xFF1A1E26);
  static const ink = Color(0xFFF4F0E8);
  static const muted = Color(0xFF8A9099);
  static const brass = Color(0xFFC9A66B);
  static const amber = Color(0xFFD4A574);
  static const mint = Color(0xFF3DBFA0);
  static const danger = Color(0xFFE57373);
  static const line = Color(0x18FFFFFF);
  static const hazeWarm = Color(0x22C9A66B);
  static const hazeCool = Color(0x141E3A4C);
}

ThemeData buildLedgerTheme() {
  final display = GoogleFonts.fraunces(
    color: LedgerColors.ink,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    height: 1.15,
  );
  final body = GoogleFonts.manrope(
    color: LedgerColors.ink,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    height: 1.35,
  );

  final scheme = ColorScheme.dark(
    surface: LedgerColors.bg,
    primary: LedgerColors.brass,
    secondary: LedgerColors.mint,
    onPrimary: const Color(0xFF1A140C),
    onSurface: LedgerColors.ink,
    error: LedgerColors.danger,
    surfaceContainerHighest: LedgerColors.elevated,
  );

  final textTheme = TextTheme(
    displayLarge: display.copyWith(fontSize: 40, fontWeight: FontWeight.w700),
    displayMedium: display.copyWith(fontSize: 32, fontWeight: FontWeight.w600),
    headlineLarge: display.copyWith(fontSize: 28, fontWeight: FontWeight.w600),
    headlineMedium: display.copyWith(fontSize: 24, fontWeight: FontWeight.w600),
    headlineSmall: display.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
    titleLarge: body.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
    titleMedium: body.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    titleSmall: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
    bodyLarge: body.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
    bodyMedium: body.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
    bodySmall: body.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: LedgerColors.muted,
    ),
    labelLarge: body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
    labelMedium: body.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: body.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: LedgerColors.muted,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: LedgerColors.bg,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: LedgerColors.ink,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: display.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: LedgerColors.voidBlack.withValues(alpha: 0.92),
      indicatorColor: LedgerColors.brass.withValues(alpha: 0.16),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final active = states.contains(WidgetState.selected);
        return GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
          color: active ? LedgerColors.ink : LedgerColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final active = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22,
          color: active ? LedgerColors.brass : LedgerColors.muted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LedgerColors.voidBlack.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LedgerColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LedgerColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: LedgerColors.brass.withValues(alpha: 0.7)),
      ),
      labelStyle: GoogleFonts.manrope(color: LedgerColors.muted),
      hintStyle: GoogleFonts.manrope(color: LedgerColors.muted.withValues(alpha: 0.7)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        backgroundColor: LedgerColors.brass,
        foregroundColor: const Color(0xFF1A140C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        foregroundColor: LedgerColors.ink,
        side: const BorderSide(color: LedgerColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: LedgerColors.brass,
        textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      color: LedgerColors.elevated.withValues(alpha: 0.88),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: LedgerColors.line),
      ),
    ),
    dividerColor: LedgerColors.line,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LedgerColors.elevated,
      contentTextStyle: GoogleFonts.manrope(color: LedgerColors.ink),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: LedgerColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: LedgerColors.surface,
      modalBackgroundColor: LedgerColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return LedgerColors.brass.withValues(alpha: 0.18);
          }
          return LedgerColors.voidBlack.withValues(alpha: 0.35);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? LedgerColors.ink
              : LedgerColors.muted;
        }),
        side: WidgetStateProperty.all(const BorderSide(color: LedgerColors.line)),
      ),
    ),
  );
}

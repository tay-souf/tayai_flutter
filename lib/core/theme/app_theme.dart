// ═══════════════════════════════════════════
//  TayAI Flutter — App Theme
//  Dark + Light ThemeData
// ═══════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ─── Dark Theme ─────────────────────────
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBackground,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.darkBackground,
          primary: AppColors.darkAccent,
          secondary: AppColors.blue,
          onSurface: AppColors.darkForeground,
        ),
        fontFamily: 'Outfit',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        textTheme: _buildTextTheme(AppColors.darkForeground),
        extensions: const [
          TayThemeExtension(
            background: AppColors.darkBackground,
            foreground: AppColors.darkForeground,
            surface100: AppColors.darkSurface100,
            surface200: AppColors.darkSurface200,
            surface300: AppColors.darkSurface300,
            borderSubtle: AppColors.darkBorderSubtle,
            borderStrong: AppColors.darkBorderStrong,
            accent: AppColors.darkAccent,
            accentGlow: AppColors.darkAccentGlow,
            secondary: Color(0xFFA3A3A3),
          ),
        ],
      );

  // ─── Light Theme ────────────────────────
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBackground,
        colorScheme: const ColorScheme.light(
          surface: AppColors.lightBackground,
          primary: AppColors.lightAccent,
          secondary: AppColors.blue,
          onSurface: AppColors.lightForeground,
        ),
        fontFamily: 'Outfit',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        textTheme: _buildTextTheme(AppColors.lightForeground),
        extensions: const [
          TayThemeExtension(
            background: AppColors.lightBackground,
            foreground: AppColors.lightForeground,
            surface100: AppColors.lightSurface100,
            surface200: AppColors.lightSurface200,
            surface300: AppColors.lightSurface300,
            borderSubtle: AppColors.lightBorderSubtle,
            borderStrong: AppColors.lightBorderStrong,
            accent: AppColors.lightAccent,
            accentGlow: AppColors.lightAccentGlow,
            secondary: Color(0xFF4F4F4F),
          ),
        ],
      );

  static TextTheme _buildTextTheme(Color baseColor) =>
      GoogleFonts.outfitTextTheme(TextTheme(
        displayLarge: TextStyle(
            color: baseColor, fontWeight: FontWeight.w300, letterSpacing: -0.5),
        displayMedium: TextStyle(color: baseColor, fontWeight: FontWeight.w300),
        headlineLarge: TextStyle(color: baseColor, fontWeight: FontWeight.bold),
        headlineMedium:
            TextStyle(color: baseColor, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: baseColor, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: baseColor, fontSize: 16),
        bodyMedium: TextStyle(color: baseColor, fontSize: 14),
        bodySmall: TextStyle(color: baseColor, fontSize: 12),
      ));
}

// ─── Custom Theme Extension ──────────────
@immutable
class TayThemeExtension extends ThemeExtension<TayThemeExtension> {
  const TayThemeExtension({
    required this.background,
    required this.foreground,
    required this.surface100,
    required this.surface200,
    required this.surface300,
    required this.borderSubtle,
    required this.borderStrong,
    required this.accent,
    required this.accentGlow,
    required this.secondary,
  });

  final Color background;
  final Color foreground;
  final Color surface100;
  final Color surface200;
  final Color surface300;
  final Color borderSubtle;
  final Color borderStrong;
  final Color accent;
  final Color accentGlow;
  final Color secondary;

  @override
  TayThemeExtension copyWith({
    Color? background,
    Color? foreground,
    Color? surface100,
    Color? surface200,
    Color? surface300,
    Color? borderSubtle,
    Color? borderStrong,
    Color? accent,
    Color? accentGlow,
    Color? secondary,
  }) =>
      TayThemeExtension(
        background: background ?? this.background,
        foreground: foreground ?? this.foreground,
        surface100: surface100 ?? this.surface100,
        surface200: surface200 ?? this.surface200,
        surface300: surface300 ?? this.surface300,
        borderSubtle: borderSubtle ?? this.borderSubtle,
        borderStrong: borderStrong ?? this.borderStrong,
        accent: accent ?? this.accent,
        accentGlow: accentGlow ?? this.accentGlow,
        secondary: secondary ?? this.secondary,
      );

  @override
  TayThemeExtension lerp(TayThemeExtension? other, double t) {
    if (other is! TayThemeExtension) return this;
    return TayThemeExtension(
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      surface100: Color.lerp(surface100, other.surface100, t)!,
      surface200: Color.lerp(surface200, other.surface200, t)!,
      surface300: Color.lerp(surface300, other.surface300, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
    );
  }
}

// ─── Helper Extension on BuildContext ────
extension TayTheme on BuildContext {
  TayThemeExtension get tay => Theme.of(this).extension<TayThemeExtension>()!;
}

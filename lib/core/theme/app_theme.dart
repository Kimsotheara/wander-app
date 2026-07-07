import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Semantic colors that flip between light and dark mode.
///
/// Widgets read these through `context.palette` instead of hard-coding
/// light-mode values.
class WanderPalette extends ThemeExtension<WanderPalette> {
  const WanderPalette({
    required this.background,
    required this.card,
    required this.border,
    required this.ink,
    required this.muted,
    required this.faint,
    required this.brand,
    required this.onAccent,
  });

  final Color background;
  final Color card;
  final Color border;
  final Color ink;
  final Color muted;
  final Color faint;

  /// Headline / brand color: deep forest on light, cream on dark.
  final Color brand;
  final Color onAccent;

  static const light = WanderPalette(
    background: AppColors.cream,
    card: AppColors.creamCard,
    border: AppColors.creamBorder,
    ink: AppColors.ink,
    muted: AppColors.muted,
    faint: AppColors.faint,
    brand: AppColors.forest,
    onAccent: Colors.white,
  );

  static const dark = WanderPalette(
    background: AppColors.forestDeep,
    card: AppColors.forest,
    border: AppColors.forestLight,
    ink: AppColors.creamText,
    muted: AppColors.mutedDark,
    faint: AppColors.faintDark,
    brand: AppColors.creamText,
    onAccent: Colors.white,
  );

  @override
  WanderPalette copyWith({
    Color? background,
    Color? card,
    Color? border,
    Color? ink,
    Color? muted,
    Color? faint,
    Color? brand,
    Color? onAccent,
  }) {
    return WanderPalette(
      background: background ?? this.background,
      card: card ?? this.card,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      brand: brand ?? this.brand,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  WanderPalette lerp(WanderPalette? other, double t) {
    if (other == null) return this;
    return WanderPalette(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, WanderPalette.light);

  static ThemeData dark() => _build(Brightness.dark, WanderPalette.dark);

  static ThemeData _build(Brightness brightness, WanderPalette palette) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: brightness,
      primary: brightness == Brightness.light
          ? AppColors.forest
          : AppColors.creamText,
      secondary: AppColors.ember,
      surface: palette.background,
    );

    final textTheme = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: palette.ink, displayColor: palette.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerColor: palette.border,
      extensions: [palette],
    );
  }
}

extension WanderThemeX on BuildContext {
  WanderPalette get palette => Theme.of(this).extension<WanderPalette>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Instrument Serif — the display face used for headings in the design.
  TextStyle serif(
    double size, {
    Color? color,
    FontStyle fontStyle = FontStyle.normal,
    double? height,
  }) {
    return GoogleFonts.instrumentSerif(
      fontSize: size,
      color: color ?? palette.brand,
      fontStyle: fontStyle,
      height: height,
    );
  }
}

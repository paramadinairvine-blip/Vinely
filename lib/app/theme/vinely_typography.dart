import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _tabular = <FontFeature>[FontFeature.tabularFigures()];

/// Builds the Vinely text theme.
///
/// Set [useGoogleFonts] to false in unit tests to avoid async font loading
/// (Plus Jakarta Sans falls back to the platform default font in that case).
TextTheme buildVinelyTextTheme(Brightness brightness, {bool useGoogleFonts = true}) {
  final base = brightness == Brightness.light
      ? Typography.englishLike2021.merge(Typography.blackHelsinki)
      : Typography.englishLike2021.merge(Typography.whiteHelsinki);

  final fontFamily = useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null;

  TextStyle style({
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    List<FontFeature> features = const <FontFeature>[],
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height / size,
      letterSpacing: letterSpacing,
      fontFeatures: features.isEmpty ? null : features,
    );
  }

  return base.copyWith(
    displayLarge: style(size: 36, weight: FontWeight.w600, height: 44, letterSpacing: -0.5, features: _tabular),
    displayMedium: style(size: 28, weight: FontWeight.w600, height: 36, letterSpacing: -0.3),
    displaySmall: style(size: 24, weight: FontWeight.w600, height: 32),
    headlineLarge: style(size: 22, weight: FontWeight.w500, height: 28),
    headlineMedium: style(size: 22, weight: FontWeight.w500, height: 28),
    headlineSmall: style(size: 20, weight: FontWeight.w500, height: 26),
    titleLarge: style(size: 18, weight: FontWeight.w500, height: 24),
    titleMedium: style(size: 16, weight: FontWeight.w500, height: 22, letterSpacing: 0.1),
    titleSmall: style(size: 14, weight: FontWeight.w500, height: 20, letterSpacing: 0.1),
    bodyLarge: style(size: 16, weight: FontWeight.w400, height: 24),
    bodyMedium: style(size: 14, weight: FontWeight.w400, height: 20, letterSpacing: 0.1),
    bodySmall: style(size: 12, weight: FontWeight.w400, height: 16, letterSpacing: 0.2),
    labelLarge: style(size: 14, weight: FontWeight.w500, height: 20, letterSpacing: 0.1),
    labelMedium: style(size: 12, weight: FontWeight.w500, height: 16, letterSpacing: 0.2),
    labelSmall: style(size: 11, weight: FontWeight.w500, height: 14, letterSpacing: 0.3),
  );
}

TextStyle vinelyNumericDisplay({Color? color, bool useGoogleFonts = true}) {
  return TextStyle(
    fontFamily: useGoogleFonts ? GoogleFonts.plusJakartaSans().fontFamily : null,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 40 / 32,
    color: color,
    fontFeatures: _tabular,
  );
}

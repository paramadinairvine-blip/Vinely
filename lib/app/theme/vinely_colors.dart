import 'package:flutter/material.dart';

abstract final class VinelyPalette {
  static const Color sage = Color(0xFF5F7A61);
  static const Color sageSoft = Color(0xFFD7E5D8);
  static const Color sageDark = Color(0xFF9DBA9F);
  static const Color sageSoftDark = Color(0xFF3D5740);

  static const Color terracotta = Color(0xFFC97B5B);
  static const Color terracottaSoft = Color(0xFFFAE0D2);
  static const Color terracottaDark = Color(0xFFE8A584);
  static const Color terracottaSoftDark = Color(0xFF5E3A28);

  static const Color amber = Color(0xFFD4A24C);
  static const Color amberDark = Color(0xFFEAC179);

  static const Color cream = Color(0xFFFAF7F2);
  static const Color creamSurface = Color(0xFFFFFFFF);
  static const Color creamVariant = Color(0xFFF0EAE0);
  static const Color creamDark = Color(0xFF1F1D1A);
  static const Color creamSurfaceDark = Color(0xFF2A2825);
  static const Color creamVariantDark = Color(0xFF3A3833);

  static const Color charcoal = Color(0xFF3A3833);
  static const Color charcoalLight = Color(0xFF1F1D1A);
  static const Color charcoalInverse = Color(0xFFE5E1DA);

  static const Color warmGray = Color(0xFF7D7670);
  static const Color warmGrayDark = Color(0xFFA39E97);

  static const Color mutedCrimson = Color(0xFFA8534A);
  static const Color mutedCrimsonDark = Color(0xFFE8978B);

  static const Color softBlue = Color(0xFF6B8AAB);
  static const Color softBlueDark = Color(0xFF9CB6D0);
}

const ColorScheme vinelyLightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: VinelyPalette.sage,
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: VinelyPalette.sageSoft,
  onPrimaryContainer: Color(0xFF1A2B1B),
  secondary: VinelyPalette.terracotta,
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: VinelyPalette.terracottaSoft,
  onSecondaryContainer: Color(0xFF3A1E10),
  tertiary: VinelyPalette.amber,
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFAE7C4),
  onTertiaryContainer: Color(0xFF3D2D0E),
  error: VinelyPalette.mutedCrimson,
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFF5D6D2),
  onErrorContainer: Color(0xFF3D1714),
  surface: VinelyPalette.cream,
  onSurface: VinelyPalette.charcoalLight,
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFFAF7F2),
  surfaceContainer: Color(0xFFF5F0E8),
  surfaceContainerHigh: VinelyPalette.creamVariant,
  surfaceContainerHighest: Color(0xFFE8E1D5),
  onSurfaceVariant: VinelyPalette.charcoal,
  outline: VinelyPalette.warmGray,
  outlineVariant: Color(0xFFC9C3BB),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: VinelyPalette.creamDark,
  onInverseSurface: VinelyPalette.cream,
  inversePrimary: VinelyPalette.sageDark,
  surfaceTint: VinelyPalette.sage,
);

const ColorScheme vinelyDarkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: VinelyPalette.sageDark,
  onPrimary: Color(0xFF1A2B1B),
  primaryContainer: VinelyPalette.sageSoftDark,
  onPrimaryContainer: VinelyPalette.sageSoft,
  secondary: VinelyPalette.terracottaDark,
  onSecondary: Color(0xFF3A1E10),
  secondaryContainer: VinelyPalette.terracottaSoftDark,
  onSecondaryContainer: VinelyPalette.terracottaSoft,
  tertiary: VinelyPalette.amberDark,
  onTertiary: Color(0xFF3D2D0E),
  tertiaryContainer: Color(0xFF5C4520),
  onTertiaryContainer: Color(0xFFFAE7C4),
  error: VinelyPalette.mutedCrimsonDark,
  onError: Color(0xFF3D1714),
  errorContainer: Color(0xFF6E2920),
  onErrorContainer: Color(0xFFF5D6D2),
  surface: VinelyPalette.creamSurfaceDark,
  onSurface: Color(0xFFF0EAE0),
  surfaceContainerLowest: Color(0xFF181613),
  surfaceContainerLow: Color(0xFF1F1D1A),
  surfaceContainer: Color(0xFF2A2825),
  surfaceContainerHigh: VinelyPalette.creamVariantDark,
  surfaceContainerHighest: Color(0xFF45423C),
  onSurfaceVariant: Color(0xFFD6CFC6),
  outline: VinelyPalette.warmGrayDark,
  outlineVariant: Color(0xFF55504A),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: VinelyPalette.cream,
  onInverseSurface: VinelyPalette.creamDark,
  inversePrimary: VinelyPalette.sage,
  surfaceTint: VinelyPalette.sageDark,
);

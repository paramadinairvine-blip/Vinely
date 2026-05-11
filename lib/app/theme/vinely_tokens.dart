import 'package:flutter/material.dart';

@immutable
class VinelySpacing {
  const VinelySpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.xxxl = 48,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  VinelySpacing lerp(VinelySpacing other, double t) {
    return VinelySpacing(
      xs: lerpDouble(xs, other.xs, t),
      sm: lerpDouble(sm, other.sm, t),
      md: lerpDouble(md, other.md, t),
      lg: lerpDouble(lg, other.lg, t),
      xl: lerpDouble(xl, other.xl, t),
      xxl: lerpDouble(xxl, other.xxl, t),
      xxxl: lerpDouble(xxxl, other.xxxl, t),
    );
  }
}

@immutable
class VinelyMotion {
  const VinelyMotion({
    this.standard = const Duration(milliseconds: 275),
    this.captureFlow = const Duration(milliseconds: 375),
    this.reflection = const Duration(milliseconds: 600),
    this.enterCurve = Curves.easeOutCubic,
    this.exitCurve = Curves.easeInCubic,
  });

  final Duration standard;
  final Duration captureFlow;
  final Duration reflection;
  final Curve enterCurve;
  final Curve exitCurve;

  VinelyMotion lerp(VinelyMotion other, double t) {
    return t < 0.5 ? this : other;
  }
}

@immutable
class VinelyShape {
  const VinelyShape({
    this.cardRadius = 12,
    this.buttonRadius = 8,
    this.sheetTopRadius = 24,
    this.dialogRadius = 16,
    this.thumbnailRadius = 8,
  });

  final double cardRadius;
  final double buttonRadius;
  final double sheetTopRadius;
  final double dialogRadius;
  final double thumbnailRadius;

  VinelyShape lerp(VinelyShape other, double t) {
    return VinelyShape(
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t),
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t),
      sheetTopRadius: lerpDouble(sheetTopRadius, other.sheetTopRadius, t),
      dialogRadius: lerpDouble(dialogRadius, other.dialogRadius, t),
      thumbnailRadius: lerpDouble(thumbnailRadius, other.thumbnailRadius, t),
    );
  }
}

@immutable
class VinelySemanticColors {
  const VinelySemanticColors({
    required this.income,
    required this.expense,
    required this.transfer,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  final Color income;
  final Color expense;
  final Color transfer;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  static const VinelySemanticColors light = VinelySemanticColors(
    income: Color(0xFF5F7A61),
    expense: Color(0xFF3A3833),
    transfer: Color(0xFF7D7670),
    success: Color(0xFF5F7A61),
    warning: Color(0xFFD4A24C),
    error: Color(0xFFA8534A),
    info: Color(0xFF6B8AAB),
  );

  static const VinelySemanticColors dark = VinelySemanticColors(
    income: Color(0xFF9DBA9F),
    expense: Color(0xFFE5E1DA),
    transfer: Color(0xFFA39E97),
    success: Color(0xFF9DBA9F),
    warning: Color(0xFFEAC179),
    error: Color(0xFFE8978B),
    info: Color(0xFF9CB6D0),
  );

  VinelySemanticColors lerp(VinelySemanticColors other, double t) {
    return VinelySemanticColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

@immutable
class VinelyTokens extends ThemeExtension<VinelyTokens> {
  const VinelyTokens({
    required this.spacing,
    required this.motion,
    required this.shape,
    required this.semanticColors,
  });

  final VinelySpacing spacing;
  final VinelyMotion motion;
  final VinelyShape shape;
  final VinelySemanticColors semanticColors;

  static const VinelyTokens light = VinelyTokens(
    spacing: VinelySpacing(),
    motion: VinelyMotion(),
    shape: VinelyShape(),
    semanticColors: VinelySemanticColors.light,
  );

  static const VinelyTokens dark = VinelyTokens(
    spacing: VinelySpacing(),
    motion: VinelyMotion(),
    shape: VinelyShape(),
    semanticColors: VinelySemanticColors.dark,
  );

  @override
  VinelyTokens copyWith({
    VinelySpacing? spacing,
    VinelyMotion? motion,
    VinelyShape? shape,
    VinelySemanticColors? semanticColors,
  }) {
    return VinelyTokens(
      spacing: spacing ?? this.spacing,
      motion: motion ?? this.motion,
      shape: shape ?? this.shape,
      semanticColors: semanticColors ?? this.semanticColors,
    );
  }

  @override
  VinelyTokens lerp(ThemeExtension<VinelyTokens>? other, double t) {
    if (other is! VinelyTokens) return this;
    return VinelyTokens(
      spacing: spacing.lerp(other.spacing, t),
      motion: motion.lerp(other.motion, t),
      shape: shape.lerp(other.shape, t),
      semanticColors: semanticColors.lerp(other.semanticColors, t),
    );
  }
}

extension VinelyTokensX on BuildContext {
  VinelyTokens get tokens {
    final tokens = Theme.of(this).extension<VinelyTokens>();
    assert(tokens != null, 'VinelyTokens missing from ThemeData. Did you forget buildVinelyTheme()?');
    return tokens ?? VinelyTokens.light;
  }
}

double lerpDouble(double a, double b, double t) => a + (b - a) * t;

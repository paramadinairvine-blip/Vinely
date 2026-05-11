import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/app/theme/theme.dart';

void main() {
  group('VinelyColors', () {
    test('light ColorScheme uses sage primary and terracotta secondary', () {
      expect(vinelyLightColorScheme.primary, const Color(0xFF5F7A61));
      expect(vinelyLightColorScheme.secondary, const Color(0xFFC97B5B));
      expect(vinelyLightColorScheme.surface, const Color(0xFFFAF7F2));
    });

    test('dark ColorScheme uses light sage primary and terracotta variants', () {
      expect(vinelyDarkColorScheme.primary, const Color(0xFF9DBA9F));
      expect(vinelyDarkColorScheme.secondary, const Color(0xFFE8A584));
      expect(vinelyDarkColorScheme.surface, const Color(0xFF2A2825));
    });

    test('error color is muted crimson, not Material default red', () {
      expect(vinelyLightColorScheme.error, const Color(0xFFA8534A));
      expect(vinelyLightColorScheme.error, isNot(Colors.red));
    });
  });

  group('VinelyTokens', () {
    test('spacing follows 4dp grid', () {
      const spacing = VinelySpacing();
      expect(spacing.xs, 4);
      expect(spacing.sm, 8);
      expect(spacing.md, 12);
      expect(spacing.lg, 16);
      expect(spacing.xl, 24);
      expect(spacing.xxl, 32);
      expect(spacing.xxxl, 48);
    });

    test('motion durations match UX spec (capture flow slower than standard)', () {
      const motion = VinelyMotion();
      expect(motion.standard, const Duration(milliseconds: 275));
      expect(motion.captureFlow, const Duration(milliseconds: 375));
      expect(motion.reflection, const Duration(milliseconds: 600));
      expect(motion.captureFlow > motion.standard, isTrue);
    });

    test('shape radii consistent with UX spec', () {
      const shape = VinelyShape();
      expect(shape.cardRadius, 12);
      expect(shape.buttonRadius, 8);
      expect(shape.sheetTopRadius, 24);
      expect(shape.dialogRadius, 16);
    });

    test('semantic colors: expense is warm charcoal, NOT red', () {
      const semantic = VinelySemanticColors.light;
      expect(semantic.expense, const Color(0xFF3A3833));
      expect(semantic.expense, isNot(Colors.red));
      expect(semantic.income, const Color(0xFF5F7A61));
    });

    test('dark semantic colors invert expense to light tone', () {
      const semantic = VinelySemanticColors.dark;
      expect(semantic.expense, const Color(0xFFE5E1DA));
      expect(semantic.income, const Color(0xFF9DBA9F));
    });

    test('copyWith preserves untouched fields', () {
      const original = VinelyTokens.light;
      final modified = original.copyWith(shape: const VinelyShape(cardRadius: 20));
      expect(modified.shape.cardRadius, 20);
      expect(modified.spacing.lg, original.spacing.lg);
      expect(modified.semanticColors.expense, original.semanticColors.expense);
    });

    test('lerp returns this when other is not VinelyTokens', () {
      const tokens = VinelyTokens.light;
      expect(tokens.lerp(null, 0.5), tokens);
    });
  });

  group('buildVinelyTheme', () {
    test('light theme wires ColorScheme, TextTheme, and VinelyTokens', () {
      final theme = buildVinelyTheme(Brightness.light, useGoogleFonts: false);
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, const Color(0xFF5F7A61));
      expect(theme.textTheme.displayMedium, isNotNull);
      final tokens = theme.extension<VinelyTokens>();
      expect(tokens, isNotNull);
      expect(tokens!.spacing.lg, 16);
      expect(tokens.semanticColors.expense, const Color(0xFF3A3833));
    });

    test('dark theme uses dark ColorScheme and dark semantic colors', () {
      final theme = buildVinelyTheme(Brightness.dark, useGoogleFonts: false);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, const Color(0xFF9DBA9F));
      final tokens = theme.extension<VinelyTokens>();
      expect(tokens!.semanticColors.expense, const Color(0xFFE5E1DA));
    });

    test('AppBar elevation is flat (0) — Vinely "tenang" feel', () {
      final theme = buildVinelyTheme(Brightness.light, useGoogleFonts: false);
      expect(theme.appBarTheme.elevation, 0);
    });
  });

  group('context.tokens helper', () {
    testWidgets('returns VinelyTokens from theme extension', (tester) async {
      VinelyTokens? captured;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
          home: Builder(
            builder: (context) {
              captured = context.tokens;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured, isNotNull);
      expect(captured!.spacing.md, 12);
    });
  });

  group('TextTheme', () {
    test('light TextTheme has all 9 expected styles populated', () {
      final tt = buildVinelyTextTheme(Brightness.light, useGoogleFonts: false);
      expect(tt.displayLarge, isNotNull);
      expect(tt.displayMedium, isNotNull);
      expect(tt.headlineMedium, isNotNull);
      expect(tt.titleLarge, isNotNull);
      expect(tt.titleMedium, isNotNull);
      expect(tt.bodyLarge, isNotNull);
      expect(tt.bodyMedium, isNotNull);
      expect(tt.labelLarge, isNotNull);
      expect(tt.labelMedium, isNotNull);
    });

    test('displayLarge size 36 sp, weight 600, letter spacing -0.5', () {
      final tt = buildVinelyTextTheme(Brightness.light, useGoogleFonts: false);
      expect(tt.displayLarge!.fontSize, 36);
      expect(tt.displayLarge!.fontWeight, FontWeight.w600);
      expect(tt.displayLarge!.letterSpacing, -0.5);
    });

    test('bodyLarge size 16 sp (default body)', () {
      final tt = buildVinelyTextTheme(Brightness.light, useGoogleFonts: false);
      expect(tt.bodyLarge!.fontSize, 16);
      expect(tt.bodyLarge!.fontWeight, FontWeight.w400);
    });

    test('numeric display style has tabular figures', () {
      final style = vinelyNumericDisplay(useGoogleFonts: false);
      expect(style.fontSize, 32);
      expect(style.fontWeight, FontWeight.w600);
      expect(style.fontFeatures, isNotNull);
      expect(style.fontFeatures!.any((f) => f.feature == 'tnum'), isTrue);
    });
  });
}

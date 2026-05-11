import 'package:flutter/material.dart';

import 'app_router.dart';
import 'theme/theme.dart';

class VinelyApp extends StatelessWidget {
  const VinelyApp({super.key, this.useGoogleFonts = true});

  /// Set to false in unit/widget tests to avoid Plus Jakarta Sans
  /// async HTTP fetch (falls back to platform default font).
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vinely',
      debugShowCheckedModeBanner: false,
      theme: buildVinelyTheme(Brightness.light, useGoogleFonts: useGoogleFonts),
      darkTheme: buildVinelyTheme(Brightness.dark, useGoogleFonts: useGoogleFonts),
      themeMode: ThemeMode.system,
      home: const AppRouter(),
    );
  }
}

class HelloVinelyScreen extends StatelessWidget {
  const HelloVinelyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final tokens = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: tokens.spacing.xxxl),
                Text(
                  'Hello Vinely',
                  style: textTheme.displayMedium?.copyWith(color: colorScheme.primary),
                ),
                SizedBox(height: tokens.spacing.sm),
                Text(
                  'Catat keuangan, tanpa drama.',
                  style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                SizedBox(height: tokens.spacing.xl),
                _PaletteRow(label: 'Sage', color: colorScheme.primary, tokens: tokens),
                SizedBox(height: tokens.spacing.md),
                _PaletteRow(label: 'Terracotta', color: colorScheme.secondary, tokens: tokens),
                SizedBox(height: tokens.spacing.md),
                _PaletteRow(label: 'Amber', color: colorScheme.tertiary, tokens: tokens),
                SizedBox(height: tokens.spacing.xl),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.spacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Saldo bulan ini', style: textTheme.titleMedium),
                        SizedBox(height: tokens.spacing.xs),
                        Builder(
                          builder: (context) {
                            final ancestor = context.findAncestorWidgetOfExactType<VinelyApp>();
                            final useGoogleFonts = ancestor?.useGoogleFonts ?? true;
                            return Text(
                              'Rp 1.234.567',
                              style: vinelyNumericDisplay(
                                color: colorScheme.onSurface,
                                useGoogleFonts: useGoogleFonts,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: tokens.spacing.sm),
                        Wrap(
                          spacing: tokens.spacing.sm,
                          runSpacing: tokens.spacing.sm,
                          children: [
                            _SemanticChip(
                              label: '+ Pemasukan',
                              color: tokens.semanticColors.income,
                              tokens: tokens,
                            ),
                            _SemanticChip(
                              label: '- Pengeluaran',
                              color: tokens.semanticColors.expense,
                              tokens: tokens,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: tokens.spacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({required this.label, required this.color, required this.tokens});

  final String label;
  final Color color;
  final VinelyTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
          ),
        ),
        SizedBox(width: tokens.spacing.md),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _SemanticChip extends StatelessWidget {
  const _SemanticChip({required this.label, required this.color, required this.tokens});

  final String label;
  final Color color;
  final VinelyTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.md,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

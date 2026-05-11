import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/lock/application/app_lock_state.dart';
import '../features/lock/presentation/pin_setup_screen.dart';
import '../features/lock/presentation/pin_unlock_screen.dart';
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
      home: const HelloVinelyScreen(),
    );
  }
}

class HelloVinelyScreen extends ConsumerWidget {
  const HelloVinelyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                        Row(
                          children: [
                            _SemanticChip(
                              label: '+ Pemasukan',
                              color: tokens.semanticColors.income,
                              tokens: tokens,
                            ),
                            SizedBox(width: tokens.spacing.sm),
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
                SizedBox(height: tokens.spacing.xl),
                _DemoNavTile(
                  title: 'Setup PIN (demo)',
                  subtitle: '6 digit + konfirmasi',
                  icon: Icons.lock_outline,
                  onTap: () => _openSetup(context, ref),
                ),
                SizedBox(height: tokens.spacing.sm),
                _DemoNavTile(
                  title: 'Unlock PIN (demo)',
                  subtitle: '3x salah → cooldown 30 detik',
                  icon: Icons.vpn_key_outlined,
                  onTap: () => _openUnlock(context, ref),
                ),
                SizedBox(height: tokens.spacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSetup(BuildContext context, WidgetRef ref) async {
    await ref.read(sharedPreferencesProvider.future);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PinSetupScreen()),
    );
  }

  Future<void> _openUnlock(BuildContext context, WidgetRef ref) async {
    await ref.read(sharedPreferencesProvider.future);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PinUnlockScreen()),
    );
  }
}

class _DemoNavTile extends StatelessWidget {
  const _DemoNavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              SizedBox(width: tokens.spacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.label,
    required this.color,
    required this.tokens,
  });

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
  const _SemanticChip({
    required this.label,
    required this.color,
    required this.tokens,
  });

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

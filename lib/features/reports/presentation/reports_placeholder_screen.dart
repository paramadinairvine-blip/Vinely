import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';

class ReportsPlaceholderScreen extends StatelessWidget {
  const ReportsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.insights_outlined,
                  size: 64,
                  color: theme.colorScheme.outline,
                ),
                SizedBox(height: tokens.spacing.lg),
                Text('Belum ada laporan', style: theme.textTheme.titleLarge),
                SizedBox(height: tokens.spacing.sm),
                Text(
                  'Laporan bulanan akan muncul setelah ada transaksi tercatat.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

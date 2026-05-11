import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme.dart';
import '../../application/dashboard_providers.dart';
import '../monthly_report_screen.dart';

class TopCategoriesCard extends ConsumerWidget {
  const TopCategoriesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final topAsync = ref.watch(topCategoriesProvider);
    final monthlyExpenseAsync = ref.watch(monthlyExpenseProvider);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Top kategori bulan ini', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            topAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return Text(
                    'Belum ada pengeluaran ter-kategorikan bulan ini.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                }
                final total = monthlyExpenseAsync.valueOrNull ?? 1;
                return Column(
                  children: [
                    for (final cat in list)
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CategoryDrilldownScreen(category: cat),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(cat.categoryName,
                                        style: theme.textTheme.bodyLarge),
                                  ),
                                  Text(_formatRupiah(cat.totalCents),
                                      style: theme.textTheme.titleSmall),
                                ],
                              ),
                              SizedBox(height: tokens.spacing.xs),
                              LinearProgressIndicator(
                                value: total == 0 ? 0 : cat.totalCents / total,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3),
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatRupiah(int cents) {
  final rupiah = cents ~/ 100;
  final s = rupiah.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

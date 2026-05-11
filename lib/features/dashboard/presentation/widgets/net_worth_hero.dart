import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme.dart';
import '../../application/dashboard_providers.dart';

class NetWorthHero extends ConsumerWidget {
  const NetWorthHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final netWorthAsync = ref.watch(netWorthProvider);
    final monthlyExpenseAsync = ref.watch(monthlyExpenseProvider);
    final monthlyIncomeAsync = ref.watch(monthlyIncomeProvider);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total saldo', style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
            SizedBox(height: tokens.spacing.xs),
            netWorthAsync.when(
              data: (v) => Text(
                _formatRupiah(v),
                style: vinelyNumericDisplay(color: theme.colorScheme.primary),
              ),
              loading: () => const SizedBox(
                height: 40, child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text('Error: $e'),
            ),
            SizedBox(height: tokens.spacing.lg),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Pemasukan bulan ini',
                    valueAsync: monthlyIncomeAsync,
                    color: tokens.semanticColors.income,
                    sign: '+',
                  ),
                ),
                SizedBox(width: tokens.spacing.md),
                Expanded(
                  child: _Stat(
                    label: 'Pengeluaran bulan ini',
                    valueAsync: monthlyExpenseAsync,
                    color: tokens.semanticColors.expense,
                    sign: '−',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.valueAsync,
    required this.color,
    required this.sign,
  });
  final String label;
  final AsyncValue<int> valueAsync;
  final Color color;
  final String sign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.all(tokens.spacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
          SizedBox(height: tokens.spacing.xs),
          valueAsync.when(
            data: (v) => Text(
              '$sign ${_formatRupiah(v)}',
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
            loading: () => const SizedBox(height: 18, child: LinearProgressIndicator()),
            error: (e, _) => Text('—', style: TextStyle(color: color)),
          ),
        ],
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

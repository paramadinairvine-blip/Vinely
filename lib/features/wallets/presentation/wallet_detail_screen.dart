import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../transactions/application/transaction_repository_provider.dart';
import '../application/wallet_repository_provider.dart';
import 'wallet_form_screen.dart';

class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final balanceAsync = ref.watch(walletBalanceProvider(wallet.id));
    final txAsync = ref.watch(recentTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(wallet.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => WalletFormScreen(existing: wallet)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          children: [
            balanceAsync.when(
              data: (b) => Text(
                _formatRupiah(b),
                style: theme.textTheme.displayMedium?.copyWith(color: theme.colorScheme.primary),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            if (wallet.type == 'credit_card' && wallet.creditLimit != null && wallet.creditLimit! > 0) ...[
              SizedBox(height: tokens.spacing.md),
              _CreditLimitBar(balance: balanceAsync.valueOrNull ?? 0, limit: wallet.creditLimit!),
            ],
            SizedBox(height: tokens.spacing.xl),
            Text('Transaksi 30 hari terakhir', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            txAsync.when(
              data: (list) {
                final relevant = list
                    .where((t) => t.walletId == wallet.id || t.counterpartWalletId == wallet.id)
                    .toList();
                if (relevant.isEmpty) {
                  return Text(
                    'Belum ada transaksi di wallet ini.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  );
                }
                return Column(
                  children: [
                    for (final t in relevant)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
                        child: Row(
                          children: [
                            Icon(_iconForType(t.type)),
                            SizedBox(width: tokens.spacing.md),
                            Expanded(child: Text(t.merchant ?? t.type)),
                            Text(_formatRupiah(t.amount)),
                          ],
                        ),
                      ),
                  ],
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreditLimitBar extends StatelessWidget {
  const _CreditLimitBar({required this.balance, required this.limit});
  final int balance;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final used = (limit - balance).clamp(0, limit);
    final pct = limit == 0 ? 0.0 : used / limit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Terpakai ${(pct * 100).toStringAsFixed(0)}% dari limit ${_formatRupiah(limit)}',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: pct, color: theme.colorScheme.secondary),
      ],
    );
  }
}

IconData _iconForType(String t) {
  switch (t) {
    case 'income':
      return Icons.south_west;
    case 'transfer':
      return Icons.swap_horiz;
    default:
      return Icons.north_east;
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

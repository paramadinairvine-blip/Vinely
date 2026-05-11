import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/wallet_repository_provider.dart';
import 'wallet_detail_screen.dart';
import 'wallet_form_screen.dart';

class WalletListScreen extends ConsumerWidget {
  const WalletListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final walletsAsync = ref.watch(activeWalletsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const WalletFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah wallet'),
      ),
      body: walletsAsync.when(
        data: (wallets) {
          if (wallets.isEmpty) {
            return Center(
              child: Text(
                'Belum ada wallet aktif.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.spacing.lg),
            itemCount: wallets.length,
            separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.sm),
            itemBuilder: (context, i) => _WalletRow(wallet: wallets[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _WalletRow extends ConsumerWidget {
  const _WalletRow({required this.wallet});
  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final balanceAsync = ref.watch(walletBalanceProvider(wallet.id));
    final color = wallet.color != null ? Color(wallet.color!) : theme.colorScheme.primary;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => WalletDetailScreen(wallet: wallet)),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
                ),
                child: Icon(Icons.account_balance_wallet_outlined, color: color),
              ),
              SizedBox(width: tokens.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wallet.name, style: theme.textTheme.titleMedium),
                    Text(
                      wallet.type,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              balanceAsync.when(
                data: (b) => Text(
                  _formatRupiah(b),
                  style: theme.textTheme.titleMedium,
                ),
                loading: () => const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                error: (e, _) => const Text('—'),
              ),
            ],
          ),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/theme.dart';
import '../../../wallets/application/wallet_repository_provider.dart';
import '../../../wallets/presentation/wallet_detail_screen.dart';

class WalletStackCard extends ConsumerWidget {
  const WalletStackCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final walletsAsync = ref.watch(activeWalletsProvider);

    return walletsAsync.maybeWhen(
      data: (wallets) {
        if (wallets.isEmpty) return const SizedBox.shrink();
        return Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wallet aktif (${wallets.length})',
                    style: theme.textTheme.titleMedium),
                SizedBox(height: tokens.spacing.sm),
                for (final w in wallets) ...[
                  _WalletStackRow(walletId: w.id, name: w.name, color: w.color, type: w.type),
                  SizedBox(height: tokens.spacing.sm),
                ],
              ],
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class _WalletStackRow extends ConsumerWidget {
  const _WalletStackRow({
    required this.walletId,
    required this.name,
    required this.color,
    required this.type,
  });

  final int walletId;
  final String name;
  final int? color;
  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final balanceAsync = ref.watch(walletBalanceProvider(walletId));
    final c = color != null ? Color(color!) : theme.colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
      onTap: () async {
        final wallet = await ref.read(walletRepositoryProvider).findById(walletId);
        if (wallet == null || !context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => WalletDetailScreen(wallet: wallet)),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.xs),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
              ),
              child: Icon(Icons.account_balance_wallet_outlined, color: c, size: 20),
            ),
            SizedBox(width: tokens.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.bodyLarge),
                  Text(type, style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
                ],
              ),
            ),
            balanceAsync.when(
              data: (b) => Text(_formatRupiah(b), style: theme.textTheme.titleSmall),
              loading: () => const SizedBox(
                width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (e, _) => const Text('—'),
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

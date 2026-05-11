import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/wallet_repository_provider.dart';

class WalletPickerSheet extends ConsumerWidget {
  const WalletPickerSheet({super.key, this.selectedId});
  final int? selectedId;

  static Future<Wallet?> show({
    required BuildContext context,
    int? selectedId,
  }) {
    return showModalBottomSheet<Wallet>(
      context: context,
      builder: (_) => WalletPickerSheet(selectedId: selectedId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final walletsAsync = ref.watch(activeWalletsProvider);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: walletsAsync.when(
          data: (wallets) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih wallet', style: theme.textTheme.titleLarge),
              SizedBox(height: tokens.spacing.md),
              for (final w in wallets)
                ListTile(
                  leading: Icon(Icons.account_balance_wallet_outlined,
                      color: w.color != null ? Color(w.color!) : theme.colorScheme.primary),
                  title: Text(w.name),
                  subtitle: Text(w.type),
                  trailing: selectedId == w.id ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(context).pop(w),
                ),
            ],
          ),
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          ),
          error: (e, _) => Text('Error: $e'),
        ),
      ),
    );
  }
}

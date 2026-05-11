import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/wallet_wizard_controller.dart';
import 'widgets/wallet_wizard_tile.dart';

class WalletWizardScreen extends ConsumerWidget {
  const WalletWizardScreen({super.key, this.onComplete});

  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final state = ref.watch(walletWizardControllerProvider);
    final controller = ref.read(walletWizardControllerProvider.notifier);

    ref.listen<WalletWizardState>(walletWizardControllerProvider, (prev, next) {
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        onComplete?.call();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih wallet kamu'),
        actions: [
          TextButton(
            onPressed: state.isSaving ? null : controller.skip,
            child: const Text('Skip — tambah nanti'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.lg,
                vertical: tokens.spacing.md,
              ),
              child: Text(
                'Aktifkan yang biasa kamu pakai. Saldo awal opsional — bisa diubah kapan saja.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.lg),
                itemCount: state.rows.length,
                separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.sm),
                itemBuilder: (context, index) {
                  final row = state.rows[index];
                  return WalletWizardTile(
                    row: row,
                    onToggle: (_) => controller.toggle(index),
                    onBalanceChanged: (t) => controller.updateBalance(index, t),
                  );
                },
              ),
            ),
            if (state.errorMessage != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.lg,
                  vertical: tokens.spacing.sm,
                ),
                child: Text(
                  state.errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.isSaving ? null : controller.submit,
                  child: Text(state.isSaving
                      ? 'Menyimpan…'
                      : 'Lanjut${state.activeCount > 0 ? " (${state.activeCount} wallet)" : ""}'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

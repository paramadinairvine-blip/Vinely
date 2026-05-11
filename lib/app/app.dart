import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/capture/presentation/capture_textbox.dart';
import '../features/transactions/application/transaction_repository_provider.dart';
import '../features/transactions/presentation/edit_transaction_sheet.dart';
import '../features/wallets/application/wallet_repository_provider.dart';
import '../features/wallets/application/wallet_wizard_controller.dart';
import '../features/wallets/presentation/wallet_wizard_screen.dart';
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

class HelloVinelyScreen extends ConsumerStatefulWidget {
  const HelloVinelyScreen({super.key});

  @override
  ConsumerState<HelloVinelyScreen> createState() => _HelloVinelyScreenState();
}

class _HelloVinelyScreenState extends ConsumerState<HelloVinelyScreen> {
  bool _wizardAttempted = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final tokens = context.tokens;
    final walletsAsync = ref.watch(activeWalletsProvider);
    final wizardSeenAsync = ref.watch(walletWizardSeenProvider);

    walletsAsync.whenData((wallets) {
      wizardSeenAsync.whenData((seen) {
        if (!seen && wallets.isEmpty && !_wizardAttempted) {
          _wizardAttempted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _openWizard();
          });
        }
      });
    });

    final wallets = walletsAsync.maybeWhen(data: (w) => w, orElse: () => const []);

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
                if (wallets.isEmpty)
                  _EmptyWalletsCallout(onAdd: _openWizard)
                else ...[
                  const CaptureTextbox(),
                  SizedBox(height: tokens.spacing.lg),
                  _WalletListCard(wallets: wallets),
                  SizedBox(height: tokens.spacing.lg),
                  const _RecentTransactionsCard(),
                ],
                SizedBox(height: tokens.spacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openWizard() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const WalletWizardScreen()),
    );
  }
}

class _EmptyWalletsCallout extends StatelessWidget {
  const _EmptyWalletsCallout({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Belum ada wallet', style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.xs),
            Text(
              'Tambah wallet pertama untuk mulai catat keuangan.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            FilledButton(
              onPressed: onAdd,
              child: const Text('Tambah wallet pertama'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletListCard extends StatelessWidget {
  const _WalletListCard({required this.wallets});

  final List<dynamic> wallets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wallet aktif (${wallets.length})', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            for (final w in wallets) ...[
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  SizedBox(width: tokens.spacing.md),
                  Expanded(
                    child: Text(
                      (w.name as String),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    _formatRupiah(w.initialBalance as int),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecentTransactionsCard extends ConsumerWidget {
  const _RecentTransactionsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final txAsync = ref.watch(recentTransactionsProvider);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaksi terakhir', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            txAsync.when(
              data: (list) => list.isEmpty
                  ? Text(
                      'Belum ada transaksi. Coba ketik di kotak di atas.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      children: [
                        for (final t in list.take(5))
                          InkWell(
                            onTap: () => EditTransactionSheet.show(
                              context: context,
                              transaction: t,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
                              child: Row(
                                children: [
                                  Icon(
                                    t.type == 'income'
                                        ? Icons.south_west
                                        : t.type == 'transfer'
                                            ? Icons.swap_horiz
                                            : Icons.north_east,
                                    color: t.type == 'income'
                                        ? tokens.semanticColors.income
                                        : t.type == 'transfer'
                                            ? tokens.semanticColors.transfer
                                            : tokens.semanticColors.expense,
                                  ),
                                  SizedBox(width: tokens.spacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                t.merchant ?? '(tanpa merchant)',
                                                style: theme.textTheme.bodyLarge,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if ((t.note ?? '').isNotEmpty)
                                              Icon(
                                                Icons.sticky_note_2_outlined,
                                                size: 14,
                                                color: theme.colorScheme.outline,
                                              ),
                                          ],
                                        ),
                                        Text(
                                          _formatDate(t.occurredAt),
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _formatRupiah(t.amount),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e', style: TextStyle(color: theme.colorScheme.error)),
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

String _formatDate(DateTime d) {
  final months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}


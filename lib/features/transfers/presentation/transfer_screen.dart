import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../transactions/application/transaction_repository_provider.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../wallets/application/wallet_wizard_controller.dart' show parseRupiahToCents;
import '../../wallets/presentation/wallet_picker_sheet.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  Wallet? _from;
  Wallet? _to;
  final _amountController = TextEditingController();
  final _feeController = TextEditingController();
  DateTime _occurredAt = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer antar wallet')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WalletPickerTile(label: 'Dari', wallet: _from, onTap: () => _pick(true)),
              SizedBox(height: tokens.spacing.md),
              _WalletPickerTile(label: 'Ke', wallet: _to, onTap: () => _pick(false)),
              SizedBox(height: tokens.spacing.md),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  prefixText: 'Rp ',
                ),
              ),
              SizedBox(height: tokens.spacing.md),
              TextField(
                controller: _feeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Biaya admin (opsional)',
                  prefixText: 'Rp ',
                ),
              ),
              SizedBox(height: tokens.spacing.md),
              Row(
                children: [
                  Icon(Icons.calendar_today, color: theme.colorScheme.outline),
                  SizedBox(width: tokens.spacing.sm),
                  Expanded(child: Text(_formatDate(_occurredAt))),
                  TextButton(onPressed: _pickDate, child: const Text('Ubah')),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: Text(_isSaving ? 'Menyimpan…' : 'Transfer'),
              ),
              SizedBox(height: tokens.spacing.md),
              Text(
                'Catatan: Transfer ini menjadi 1 baris transaksi (type=transfer). '
                'Mempengaruhi saldo dua wallet tapi TIDAK masuk laporan '
                'pengeluaran/pemasukan.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(bool isFrom) async {
    final picked = await WalletPickerSheet.show(
      context: context,
      selectedId: isFrom ? _from?.id : _to?.id,
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _occurredAt = picked);
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_from == null || _to == null || _from!.id == _to!.id) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Pilih dua wallet berbeda.')),
      );
      return;
    }
    final amount = parseRupiahToCents(_amountController.text);
    if (amount <= 0) {
      messenger.showSnackBar(const SnackBar(content: Text('Jumlah harus > 0.')));
      return;
    }
    final fee = parseRupiahToCents(_feeController.text);
    setState(() => _isSaving = true);
    final repo = ref.read(transactionRepositoryProvider);
    await repo.add(NewTransaction(
      type: 'transfer',
      amountCents: amount,
      walletId: _from!.id,
      counterpartWalletId: _to!.id,
      occurredAt: _occurredAt.toUtc(),
      merchant: '${_from!.name} → ${_to!.name}',
      source: 'transfer',
    ));
    if (fee > 0) {
      await repo.add(NewTransaction(
        type: 'expense',
        amountCents: fee,
        walletId: _from!.id,
        occurredAt: _occurredAt.toUtc(),
        merchant: 'Biaya transfer',
        note: 'Auto dari transfer ${_from!.name} → ${_to!.name}',
        source: 'transfer',
      ));
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
    messenger.showSnackBar(const SnackBar(content: Text('Transfer tersimpan.')));
  }
}

class _WalletPickerTile extends StatelessWidget {
  const _WalletPickerTile({required this.label, required this.wallet, required this.onTap});
  final String label;
  final Wallet? wallet;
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
              Text(label, style: theme.textTheme.titleMedium),
              SizedBox(width: tokens.spacing.md),
              Expanded(
                child: Text(
                  wallet?.name ?? 'Pilih wallet…',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: wallet == null
                        ? theme.colorScheme.outline
                        : theme.colorScheme.onSurface,
                  ),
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

String _formatDate(DateTime d) {
  final m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

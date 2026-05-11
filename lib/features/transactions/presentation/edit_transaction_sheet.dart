import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../wallets/application/wallet_repository_provider.dart';
import '../application/transaction_repository_provider.dart';

class EditTransactionSheet extends ConsumerStatefulWidget {
  const EditTransactionSheet({super.key, required this.transaction});

  final Transaction transaction;

  static Future<bool?> show({
    required BuildContext context,
    required Transaction transaction,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditTransactionSheet(transaction: transaction),
    );
  }

  @override
  ConsumerState<EditTransactionSheet> createState() => _EditTransactionSheetState();
}

class _EditTransactionSheetState extends ConsumerState<EditTransactionSheet> {
  late TextEditingController _amountController;
  late TextEditingController _merchantController;
  late TextEditingController _noteController;
  Wallet? _selectedWallet;
  late DateTime _occurredAt;
  bool _showNote = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: (widget.transaction.amount ~/ 100).toString(),
    );
    _merchantController = TextEditingController(text: widget.transaction.merchant ?? '');
    _noteController = TextEditingController(text: widget.transaction.note ?? '');
    _occurredAt = widget.transaction.occurredAt;
    _showNote = (widget.transaction.note ?? '').isNotEmpty;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final walletsAsync = ref.watch(activeWalletsProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            Text('Edit transaksi', style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.lg),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                prefixText: 'Rp ',
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _merchantController,
              decoration: const InputDecoration(labelText: 'Merchant'),
            ),
            SizedBox(height: tokens.spacing.md),
            walletsAsync.when(
              data: (wallets) {
                _selectedWallet ??= wallets.firstWhere(
                  (w) => w.id == widget.transaction.walletId,
                  orElse: () => wallets.first,
                );
                return DropdownButtonFormField<Wallet>(
                  initialValue: _selectedWallet,
                  decoration: const InputDecoration(labelText: 'Wallet'),
                  items: wallets
                      .map((w) => DropdownMenuItem<Wallet>(value: w, child: Text(w.name)))
                      .toList(),
                  onChanged: (w) => setState(() => _selectedWallet = w),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            SizedBox(height: tokens.spacing.md),
            if (_showNote)
              TextField(
                controller: _noteController,
                maxLength: 200,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: 'mis. "untuk klien X", "trip Bali"',
                ),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showNote = true),
                  icon: const Icon(Icons.note_add_outlined),
                  label: const Text('Tambah catatan'),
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
            SizedBox(height: tokens.spacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _confirmDelete,
                    icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                    label: Text('Hapus',
                        style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ),
                SizedBox(width: tokens.spacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.md),
          ],
        ),
      ),
    );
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
    final rupiah =
        int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (rupiah <= 0 || _selectedWallet == null) return;
    final patch = TransactionsCompanion(
      amount: Value(rupiah * 100),
      walletId: Value(_selectedWallet!.id),
      merchant: Value(_merchantController.text.isEmpty ? null : _merchantController.text),
      note: Value(_noteController.text.isEmpty ? null : _noteController.text),
      occurredAt: Value(_occurredAt.toUtc()),
    );
    await ref.read(transactionRepositoryProvider).updateById(widget.transaction.id, patch);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tersimpan.')));
  }

  Future<void> _confirmDelete() async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Tidak bisa diundo setelah dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(transactionRepositoryProvider).deleteById(widget.transaction.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dihapus.')));
  }
}

String _formatDate(DateTime d) {
  final months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../transactions/application/transaction_repository_provider.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../wallets/application/wallet_repository_provider.dart';
import '../domain/parsed_transaction.dart';

class CaptureConfirmSheet extends ConsumerStatefulWidget {
  const CaptureConfirmSheet({super.key, required this.parsed});

  final ParsedTransaction parsed;

  static Future<bool?> show({
    required BuildContext context,
    required ParsedTransaction parsed,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CaptureConfirmSheet(parsed: parsed),
    );
  }

  @override
  ConsumerState<CaptureConfirmSheet> createState() => _CaptureConfirmSheetState();
}

class _CaptureConfirmSheetState extends ConsumerState<CaptureConfirmSheet> {
  late TextEditingController _amountController;
  late TextEditingController _merchantController;
  late TextEditingController _noteController;
  Wallet? _selectedWallet;
  DateTime _occurredAt = DateTime.now();
  bool _isSaving = false;
  bool _showNote = false;

  @override
  void initState() {
    super.initState();
    final cents = widget.parsed.amountCents ?? 0;
    _amountController = TextEditingController(text: (cents ~/ 100).toString());
    _merchantController = TextEditingController(text: widget.parsed.merchant ?? '');
    _noteController = TextEditingController();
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
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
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
            Text('Konfirmasi transaksi', style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.lg),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah (Rp)',
                prefixText: 'Rp ',
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _merchantController,
              decoration: const InputDecoration(labelText: 'Merchant'),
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
            walletsAsync.when(
              data: (wallets) {
                if (wallets.isEmpty) {
                  return Text(
                    'Tidak ada wallet aktif. Tambah wallet dulu di home.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  );
                }
                _selectedWallet ??= wallets.first;
                return DropdownButtonFormField<Wallet>(
                  initialValue: _selectedWallet,
                  decoration: const InputDecoration(labelText: 'Wallet'),
                  items: wallets
                      .map((w) => DropdownMenuItem<Wallet>(
                            value: w,
                            child: Text(w.name),
                          ))
                      .toList(),
                  onChanged: (w) => setState(() => _selectedWallet = w),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            SizedBox(height: tokens.spacing.md),
            Row(
              children: [
                Icon(Icons.calendar_today, color: theme.colorScheme.outline),
                SizedBox(width: tokens.spacing.sm),
                Expanded(
                  child: Text(
                    _formatDate(_occurredAt),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text('Ubah'),
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Batal'),
                  ),
                ),
                SizedBox(width: tokens.spacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving || _selectedWallet == null ? null : _save,
                    child: Text(_isSaving ? 'Menyimpan…' : 'Simpan'),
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
    final wallet = _selectedWallet;
    if (wallet == null) return;
    final rupiah = int.tryParse(
            _amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
    if (rupiah <= 0) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(transactionRepositoryProvider).add(
            NewTransaction(
              type: widget.parsed.type,
              amountCents: rupiah * 100,
              walletId: wallet.id,
              occurredAt: _occurredAt.toUtc(),
              merchant: _merchantController.text.isEmpty ? null : _merchantController.text,
              note: _noteController.text.isEmpty ? null : _noteController.text,
              source: widget.parsed.merchant?.contains('lump') ?? false
                  ? 'lump_sum'
                  : 'manual',
            ),
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tersimpan.')),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal simpan: $e')),
      );
    }
  }
}

String _formatDate(DateTime d) {
  final months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

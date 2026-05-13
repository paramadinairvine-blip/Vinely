import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../categories/application/category_repository_provider.dart';
import '../../transactions/application/transaction_repository_provider.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../wallets/application/wallet_repository_provider.dart';
import '../domain/parsed_transaction.dart';
import '../domain/suggestion_engine.dart';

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
  int? _selectedCategoryId;
  bool _categoryManuallySet = false;
  bool _walletManuallySet = false;
  bool _suggestionApplied = false;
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
    final historyAsync = ref.watch(suggestionHistoryProvider);

    // Apply history-based suggestion once, when both wallets + history are
    // available and the user hasn't manually overridden anything yet.
    final suggestion = historyAsync.when<Suggestion>(
      data: (h) => SuggestionEngine(h).suggestFor(widget.parsed.merchant),
      loading: () => Suggestion.none,
      error: (_, _) => Suggestion.none,
    );
    if (!_suggestionApplied && suggestion.hasSignal) {
      _suggestionApplied = true;
      if (!_categoryManuallySet && suggestion.categoryId != null) {
        _selectedCategoryId = suggestion.categoryId;
      }
      // Wallet only auto-applied when user hasn't touched it AND we still
      // hold the wallet default (i.e. confirm sheet's first paint).
      if (!_walletManuallySet && _selectedWallet == null && suggestion.walletId != null) {
        // Will be honored on the next data branch when wallets resolve.
      }
    }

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
            if (suggestion.hasSignal)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.sm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: const Icon(Icons.history, size: 16),
                    label: Text(
                      'Saran dari riwayat (${suggestion.confidence}%)',
                      style: theme.textTheme.labelSmall,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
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
                if (_selectedWallet == null) {
                  // Prefer history suggestion if we have one and user hasn't
                  // touched the wallet yet; fall back to the first wallet.
                  final suggestedWalletId =
                      !_walletManuallySet ? suggestion.walletId : null;
                  _selectedWallet = wallets.firstWhere(
                    (w) => w.id == suggestedWalletId,
                    orElse: () => wallets.first,
                  );
                  _selectedCategoryId ??= _selectedWallet?.defaultCategoryId;
                }
                return DropdownButtonFormField<Wallet>(
                  initialValue: _selectedWallet,
                  decoration: const InputDecoration(labelText: 'Wallet'),
                  items: wallets
                      .map((w) => DropdownMenuItem<Wallet>(
                            value: w,
                            child: Text(w.name),
                          ))
                      .toList(),
                  onChanged: (w) => setState(() {
                    _selectedWallet = w;
                    _walletManuallySet = true;
                    if (!_categoryManuallySet) {
                      _selectedCategoryId = w?.defaultCategoryId;
                    }
                  }),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            SizedBox(height: tokens.spacing.md),
            _CategoryPicker(
              value: _selectedCategoryId,
              onChanged: (id) => setState(() {
                _selectedCategoryId = id;
                _categoryManuallySet = true;
              }),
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
              categoryId: _selectedCategoryId,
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

class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker({required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(activeCategoriesProvider);
    return async.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
      data: (cats) {
        // Coerce value to a valid id (or null) so we don't crash if a wallet's
        // default points to a soft-deleted category.
        final ids = cats.map((c) => c.id).toSet();
        final safeValue = ids.contains(value) ? value : null;
        return DropdownButtonFormField<int?>(
          initialValue: safeValue,
          decoration: const InputDecoration(labelText: 'Kategori'),
          items: <DropdownMenuItem<int?>>[
            const DropdownMenuItem<int?>(value: null, child: Text('— Tanpa kategori —')),
            ...cats.map((c) => DropdownMenuItem<int?>(value: c.id, child: Text(c.name))),
          ],
          onChanged: onChanged,
        );
      },
    );
  }
}

String _formatDate(DateTime d) {
  final months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

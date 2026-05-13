import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../categories/application/category_repository_provider.dart';
import '../application/wallet_repository_provider.dart';
import '../application/wallet_wizard_controller.dart' show parseRupiahToCents;
import '../data/wallet_repository.dart';

const _types = <String, String>{
  'cash': 'Cash',
  'bank': 'Bank',
  'ewallet': 'E-wallet',
  'credit_card': 'Kartu Kredit',
};

class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key, this.existing});
  final Wallet? existing;

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen> {
  late TextEditingController _name;
  late TextEditingController _balance;
  late TextEditingController _limit;
  String _type = 'cash';
  int? _defaultCategoryId;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _balance = TextEditingController(text: e == null ? '' : (e.initialBalance ~/ 100).toString());
    _limit = TextEditingController(
        text: e?.creditLimit == null ? '' : ((e!.creditLimit ?? 0) ~/ 100).toString());
    _type = e?.type ?? 'cash';
    _defaultCategoryId = e?.defaultCategoryId;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit wallet' : 'Tambah wallet'),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama wallet')),
            SizedBox(height: tokens.spacing.md),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipe'),
              items: _types.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? 'cash'),
            ),
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _balance,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Saldo awal', prefixText: 'Rp '),
            ),
            if (_type == 'credit_card') ...[
              SizedBox(height: tokens.spacing.md),
              TextField(
                controller: _limit,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Limit kartu', prefixText: 'Rp '),
              ),
            ],
            SizedBox(height: tokens.spacing.md),
            _DefaultCategoryPicker(
              value: _defaultCategoryId,
              onChanged: (id) => setState(() => _defaultCategoryId = id),
            ),
            SizedBox(height: tokens.spacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final repo = ref.read(walletRepositoryProvider);
    final balanceCents = parseRupiahToCents(_balance.text);
    final limitText = _limit.text.trim();
    final limitCents = limitText.isEmpty ? null : parseRupiahToCents(limitText);
    if (_name.text.trim().isEmpty) return;
    if (widget.existing == null) {
      final newId = await repo.insert(NewWallet(
        name: _name.text.trim(),
        type: _type,
        initialBalanceCents: balanceCents,
      ));
      // insert helper doesn't take credit_limit / default_category — patch in.
      if ((_type == 'credit_card' && limitCents != null) ||
          _defaultCategoryId != null) {
        await repo.update(newId, WalletsCompanion(
          creditLimit: Value(_type == 'credit_card' ? limitCents : null),
          defaultCategoryId: Value(_defaultCategoryId),
        ));
      }
    } else {
      await repo.update(widget.existing!.id, WalletsCompanion(
        name: Value(_name.text.trim()),
        type: Value(_type),
        initialBalance: Value(balanceCents),
        creditLimit: Value(_type == 'credit_card' ? limitCents : null),
        defaultCategoryId: Value(_defaultCategoryId),
      ));
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus wallet?'),
        content: const Text(
          'Transaksi yang terkait akan tetap ada (soft delete — wallet di-set tidak aktif).',
        ),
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
    await ref.read(walletRepositoryProvider).deactivate(widget.existing!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _DefaultCategoryPicker extends ConsumerWidget {
  const _DefaultCategoryPicker({required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(activeCategoriesProvider);
    return async.when(
      loading: () => const ListTile(
        title: Text('Kategori default (opsional)'),
        subtitle: Text('Memuat...'),
      ),
      error: (e, _) => ListTile(
        title: const Text('Kategori default (opsional)'),
        subtitle: Text('Error: $e'),
      ),
      data: (cats) {
        // Coerce away stale ids — if a previously-chosen category was soft
        // deleted, fall back to null so the dropdown doesn't crash on build.
        final ids = cats.map((c) => c.id).toSet();
        final safeValue = ids.contains(value) ? value : null;
        return DropdownButtonFormField<int?>(
          initialValue: safeValue,
          decoration: const InputDecoration(
            labelText: 'Kategori default (opsional)',
            helperText: 'Auto-pilih saat catat transaksi dari wallet ini',
          ),
          items: <DropdownMenuItem<int?>>[
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('— Tidak ada —'),
            ),
            ...cats.map(
              (c) => DropdownMenuItem<int?>(
                value: c.id,
                child: Text(c.name),
              ),
            ),
          ],
          onChanged: onChanged,
        );
      },
    );
  }
}

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../wallets/application/wallet_wizard_controller.dart' show parseRupiahToCents;
import '../application/pocket_repository_provider.dart';

class PocketFormScreen extends ConsumerStatefulWidget {
  const PocketFormScreen({super.key, this.existing});
  final Pocket? existing;

  @override
  ConsumerState<PocketFormScreen> createState() => _PocketFormScreenState();
}

class _PocketFormScreenState extends ConsumerState<PocketFormScreen> {
  late TextEditingController _name;
  late TextEditingController _target;
  late TextEditingController _initial;
  late TextEditingController _notes;
  int _color = 0xFF5F7A61;

  static const _palette = <int>[
    0xFF5F7A61, 0xFFC97B5B, 0xFFD4A24C, 0xFF9DBA9F,
    0xFFE8A584, 0xFFA8534A, 0xFF6B8AAB, 0xFF7D7670,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _target = TextEditingController(
        text: (e?.targetAmount ?? 0) == 0 ? '' : ((e!.targetAmount ?? 0) ~/ 100).toString());
    _initial = TextEditingController(
        text: e == null ? '' : (e.currentAmount ~/ 100).toString());
    _notes = TextEditingController(text: e?.notes ?? '');
    _color = e?.color ?? _palette.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _initial.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit kantong' : 'Tambah kantong'),
        actions: [
          if (isEdit)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama kantong',
                hintText: 'mis. "Liburan Bali", "Dana Darurat", "Hadiah ortu"',
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _target,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Target (opsional)',
                prefixText: 'Rp ',
                hintText: 'Kosongkan kalau tidak ada target',
              ),
            ),
            if (!isEdit) ...[
              SizedBox(height: tokens.spacing.md),
              TextField(
                controller: _initial,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Saldo awal (opsional)',
                  prefixText: 'Rp ',
                ),
              ),
            ],
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _notes,
              maxLength: 200,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            SizedBox(height: tokens.spacing.lg),
            Text('Warna', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                for (final c in _palette)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: _color == c
                            ? Border.all(color: theme.colorScheme.onSurface, width: 2)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: tokens.spacing.xl),
            FilledButton(onPressed: _save, child: Text(isEdit ? 'Simpan' : 'Tambah')),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final repo = ref.read(pocketRepositoryProvider);
    final target = parseRupiahToCents(_target.text);
    final initial = parseRupiahToCents(_initial.text);
    if (widget.existing == null) {
      await repo.insert(
        name: _name.text.trim(),
        colorValue: _color,
        targetAmountCents: target == 0 ? null : target,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        initialAmountCents: initial,
      );
    } else {
      await repo.update(widget.existing!.id, PocketsCompanion(
        name: Value(_name.text.trim()),
        color: Value(_color),
        targetAmount: Value(target == 0 ? null : target),
        notes: Value(_notes.text.trim().isEmpty ? null : _notes.text.trim()),
      ));
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final theme = Theme.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kantong?'),
        content: const Text('Kantong di-nonaktifkan (soft delete). Saldo yang ada akan ikut hilang dari view.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(pocketRepositoryProvider).deactivate(widget.existing!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

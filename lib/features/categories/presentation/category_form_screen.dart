import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/category_repository_provider.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({super.key, this.existing});
  final Category? existing;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  late TextEditingController _name;
  int _color = 0xFF5F7A61;

  static const _palette = <int>[
    0xFF5F7A61, 0xFFC97B5B, 0xFFD4A24C, 0xFF9DBA9F,
    0xFFE8A584, 0xFFA8534A, 0xFF6B8AAB, 0xFF7D7670,
  ];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _color = widget.existing?.color ?? _palette.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit kategori' : 'Tambah kategori'),
        actions: [
          if (isEdit && !widget.existing!.isDefault)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nama kategori'),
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
              const Spacer(),
              FilledButton(onPressed: _save, child: Text(isEdit ? 'Simpan' : 'Tambah')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    final repo = ref.read(categoryRepositoryProvider);
    if (widget.existing == null) {
      await repo.insert(name: _name.text.trim(), colorValue: _color);
    } else {
      await repo.update(widget.existing!.id, CategoriesCompanion(
        name: Value(_name.text.trim()),
        color: Value(_color),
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
        title: const Text('Hapus kategori?'),
        content: const Text('Transaksi yang sudah pakai kategori ini akan jadi tanpa kategori.'),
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
    await ref.read(categoryRepositoryProvider).deactivate(widget.existing!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

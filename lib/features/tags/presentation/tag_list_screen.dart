import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/tag_repository_provider.dart';

class TagListScreen extends ConsumerStatefulWidget {
  const TagListScreen({super.key});

  @override
  ConsumerState<TagListScreen> createState() => _TagListScreenState();
}

class _TagListScreenState extends ConsumerState<TagListScreen> {
  final _newTagController = TextEditingController();

  @override
  void dispose() {
    _newTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tagsAsync = ref.watch(tagsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tag')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newTagController,
                      decoration: const InputDecoration(
                        labelText: 'Tag baru',
                        hintText: 'mis. "bisnis", "bali-2026"',
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spacing.md),
                  FilledButton(onPressed: _add, child: const Text('Tambah')),
                ],
              ),
              SizedBox(height: tokens.spacing.lg),
              Expanded(
                child: tagsAsync.when(
                  data: (tags) => tags.isEmpty
                      ? const Center(child: Text('Belum ada tag.'))
                      : Wrap(
                          spacing: tokens.spacing.sm,
                          runSpacing: tokens.spacing.sm,
                          children: [
                            for (final t in tags)
                              InputChip(
                                label: Text(t.name),
                                onDeleted: () =>
                                    ref.read(tagRepositoryProvider).deleteById(t.id),
                              ),
                          ],
                        ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _add() async {
    final name = _newTagController.text.trim();
    if (name.isEmpty) return;
    try {
      await ref.read(tagRepositoryProvider).insert(name);
      _newTagController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tag "$name" sudah ada atau gagal disimpan.')),
      );
    }
  }
}

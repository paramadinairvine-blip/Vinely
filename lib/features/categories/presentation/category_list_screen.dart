import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/category_repository_provider.dart';
import 'category_form_screen.dart';

class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CategoryFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return Center(child: Text('Belum ada kategori.', style: theme.textTheme.bodyMedium));
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.spacing.lg),
            itemCount: categories.length,
            separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.sm),
            itemBuilder: (context, i) => _CategoryRow(category: categories[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = category.color != null ? Color(category.color!) : theme.colorScheme.primary;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => CategoryFormScreen(existing: category)),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
                ),
                child: Icon(Icons.category_outlined, color: color),
              ),
              SizedBox(width: tokens.spacing.md),
              Expanded(child: Text(category.name, style: theme.textTheme.titleMedium)),
              if (category.isDefault)
                Text(
                  'default',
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
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database_provider.dart';
import '../../../data/database/database.dart';
import '../data/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(appDatabaseProvider));
});

/// Resolves to the seed count (0 = already seeded). Eagerly invoked at
/// app start so the categories table is ready before any picker opens.
final categoriesSeedProvider = FutureProvider<int>((ref) {
  return ref.watch(categoryRepositoryProvider).seedDefaultsIfEmpty();
});

final activeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  ref.watch(categoriesSeedProvider);
  return ref.watch(categoryRepositoryProvider).watchActive();
});

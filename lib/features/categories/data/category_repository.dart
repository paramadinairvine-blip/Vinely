import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';
import 'default_categories.dart';

class CategoryRepository {
  CategoryRepository(this._db);
  final AppDatabase _db;

  Future<List<Category>> listActive() {
    return (_db.select(_db.categories)
          ..where((c) => c.isActive.equals(true))
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.name)]))
        .get();
  }

  Stream<List<Category>> watchActive() {
    return (_db.select(_db.categories)
          ..where((c) => c.isActive.equals(true))
          ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.name)]))
        .watch();
  }

  Future<int> insert({
    required String name,
    String? icon,
    int? colorValue,
    bool isDefault = false,
  }) {
    final now = DateTime.now().toUtc();
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name,
            createdAt: now,
            updatedAt: now,
            icon: Value(icon),
            color: Value(colorValue),
            isDefault: Value(isDefault),
          ),
        );
  }

  Future<bool> update(int id, CategoriesCompanion patch) async {
    final affected = await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      patch.copyWith(updatedAt: Value(DateTime.now().toUtc())),
    );
    return affected > 0;
  }

  Future<bool> deactivate(int id) =>
      update(id, const CategoriesCompanion(isActive: Value(false)));

  /// Idempotent — adds defaults only if none exist. Returns the count of
  /// rows actually inserted (0 means already seeded).
  Future<int> seedDefaultsIfEmpty() async {
    final existing = await listActive();
    if (existing.isNotEmpty) return 0;
    final now = DateTime.now().toUtc();
    var inserted = 0;
    await _db.batch((batch) {
      for (var i = 0; i < defaultCategories.length; i++) {
        final c = defaultCategories[i];
        batch.insert(
          _db.categories,
          CategoriesCompanion.insert(
            name: c.name,
            createdAt: now,
            updatedAt: now,
            icon: const Value(null),
            color: Value(c.colorValue),
            isDefault: const Value(true),
            sortOrder: Value(i),
          ),
        );
        inserted++;
      }
    });
    return inserted;
  }
}

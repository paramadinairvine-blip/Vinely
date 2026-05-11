import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class PocketRepository {
  PocketRepository(this._db);
  final AppDatabase _db;

  Stream<List<Pocket>> watchActive() {
    return (_db.select(_db.pockets)
          ..where((p) => p.isActive.equals(true))
          ..orderBy([(p) => OrderingTerm.asc(p.sortOrder), (p) => OrderingTerm.asc(p.name)]))
        .watch();
  }

  Future<Pocket?> findById(int id) {
    return (_db.select(_db.pockets)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  Future<int> insert({
    required String name,
    int? colorValue,
    int? targetAmountCents,
    String? notes,
    int initialAmountCents = 0,
  }) {
    final now = DateTime.now().toUtc();
    return _db.into(_db.pockets).insert(
          PocketsCompanion.insert(
            name: name,
            createdAt: now,
            updatedAt: now,
            color: Value(colorValue),
            targetAmount: Value(targetAmountCents),
            notes: Value(notes),
            currentAmount: Value(initialAmountCents),
          ),
        );
  }

  Future<bool> update(int id, PocketsCompanion patch) async {
    final affected = await (_db.update(_db.pockets)..where((p) => p.id.equals(id))).write(
      patch.copyWith(updatedAt: Value(DateTime.now().toUtc())),
    );
    return affected > 0;
  }

  Future<bool> deactivate(int id) =>
      update(id, const PocketsCompanion(isActive: Value(false)));

  /// Adjusts current balance by [deltaCents] (positive = adds, negative = subtracts).
  /// Clamps at 0 — pockets can't go negative.
  Future<bool> adjust(int id, int deltaCents) async {
    final p = await findById(id);
    if (p == null) return false;
    final next = (p.currentAmount + deltaCents).clamp(0, 1 << 53);
    return update(id, PocketsCompanion(currentAmount: Value(next)));
  }
}

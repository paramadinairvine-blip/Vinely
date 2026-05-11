import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class NewWallet {
  const NewWallet({
    required this.name,
    required this.type,
    required this.initialBalanceCents,
    this.icon,
    this.colorValue,
  });

  final String name;
  final String type;
  final int initialBalanceCents;
  final String? icon;
  final int? colorValue;
}

class WalletRepository {
  WalletRepository(this._db);

  final AppDatabase _db;

  Future<List<int>> addInitialWallets(List<NewWallet> wallets) async {
    final now = DateTime.now().toUtc();
    final ids = <int>[];
    await _db.transaction(() async {
      for (final w in wallets) {
        final id = await _db.into(_db.wallets).insert(
              WalletsCompanion.insert(
                name: w.name,
                type: w.type,
                initialBalance: w.initialBalanceCents,
                createdAt: now,
                updatedAt: now,
                icon: Value(w.icon),
                color: Value(w.colorValue),
              ),
            );
        ids.add(id);
      }
    });
    return ids;
  }

  Future<List<Wallet>> listAll() {
    return (_db.select(_db.wallets)
          ..orderBy([(w) => OrderingTerm.asc(w.sortOrder)])
          ..where((w) => w.isActive.equals(true)))
        .get();
  }

  Stream<List<Wallet>> watchActive() {
    return (_db.select(_db.wallets)
          ..orderBy([(w) => OrderingTerm.asc(w.sortOrder)])
          ..where((w) => w.isActive.equals(true)))
        .watch();
  }

  Future<int> insert(NewWallet w) {
    final now = DateTime.now().toUtc();
    return _db.into(_db.wallets).insert(
          WalletsCompanion.insert(
            name: w.name,
            type: w.type,
            initialBalance: w.initialBalanceCents,
            createdAt: now,
            updatedAt: now,
            icon: Value(w.icon),
            color: Value(w.colorValue),
          ),
        );
  }

  Future<bool> update(int id, WalletsCompanion patch) async {
    final affected = await (_db.update(_db.wallets)..where((w) => w.id.equals(id))).write(
      patch.copyWith(updatedAt: Value(DateTime.now().toUtc())),
    );
    return affected > 0;
  }

  /// Soft-delete: keep historical transactions linkable, just flip is_active.
  Future<bool> deactivate(int id) async {
    return update(id, const WalletsCompanion(isActive: Value(false)));
  }

  Future<Wallet?> findById(int id) =>
      (_db.select(_db.wallets)..where((w) => w.id.equals(id))).getSingleOrNull();
}

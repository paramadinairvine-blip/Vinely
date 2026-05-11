import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';

AppDatabase _buildTestDatabase() => AppDatabase(NativeDatabase.memory());

DateTime _ts(int year, int month, int day, [int hour = 12]) =>
    DateTime.utc(year, month, day, hour);

Future<int> _seedWallet(AppDatabase db, {String name = 'Dompet'}) {
  final now = _ts(2026, 5, 11);
  return db.into(db.wallets).insert(
        WalletsCompanion.insert(
          name: name,
          type: 'cash',
          initialBalance: 1000000,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

Future<int> _seedCategory(AppDatabase db, {String name = 'Makan'}) {
  final now = _ts(2026, 5, 11);
  return db.into(db.categories).insert(
        CategoriesCompanion.insert(
          name: name,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = _buildTestDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema reachable', () {
    test('wallets CRUD', () async {
      final id = await _seedWallet(db);
      expect(id, greaterThan(0));

      final row = await (db.select(db.wallets)..where((w) => w.id.equals(id))).getSingle();
      expect(row.name, 'Dompet');
      expect(row.type, 'cash');
      expect(row.initialBalance, 1000000);
      expect(row.isActive, isTrue);

      await (db.update(db.wallets)..where((w) => w.id.equals(id))).write(
        WalletsCompanion(name: const Value('Dompet Utama'), updatedAt: Value(_ts(2026, 5, 12))),
      );
      final updated = await (db.select(db.wallets)..where((w) => w.id.equals(id))).getSingle();
      expect(updated.name, 'Dompet Utama');

      final deleted = await (db.delete(db.wallets)..where((w) => w.id.equals(id))).go();
      expect(deleted, 1);
    });

    test('categories CRUD', () async {
      final id = await _seedCategory(db);
      final row = await (db.select(db.categories)..where((c) => c.id.equals(id))).getSingle();
      expect(row.name, 'Makan');
      expect(row.isDefault, isFalse);
      expect(row.isActive, isTrue);
    });

    test('tags unique name', () async {
      final now = _ts(2026, 5, 11);
      await db.into(db.tags).insert(TagsCompanion.insert(name: 'penting', createdAt: now));
      expect(
        () => db.into(db.tags).insert(TagsCompanion.insert(name: 'penting', createdAt: now)),
        throwsA(isA<Exception>()),
      );
    });

    test('settings key-value', () async {
      final now = _ts(2026, 5, 11);
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: 'theme.mode', value: 'system', updatedAt: now),
          );
      final row = await (db.select(db.settings)..where((s) => s.key.equals('theme.mode'))).getSingle();
      expect(row.value, 'system');
    });

    test('transactions FK + insert', () async {
      final walletId = await _seedWallet(db);
      final categoryId = await _seedCategory(db);
      final now = _ts(2026, 5, 11);

      final txId = await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              type: 'expense',
              amount: 15000,
              walletId: walletId,
              occurredAt: now,
              createdAt: now,
              updatedAt: now,
              categoryId: Value(categoryId),
              merchant: const Value('Warung Bu Tini'),
            ),
          );
      expect(txId, greaterThan(0));

      final tx = await (db.select(db.transactions)..where((t) => t.id.equals(txId))).getSingle();
      expect(tx.amount, 15000);
      expect(tx.currency, 'IDR');
      expect(tx.source, 'manual');
      expect(tx.timezone, 'Asia/Jakarta');
      expect(tx.isUncategorized, isFalse);
      expect(tx.merchant, 'Warung Bu Tini');
    });

    test('transfer: counterpart_wallet_id pairs two wallets', () async {
      final walletA = await _seedWallet(db, name: 'Dompet');
      final walletB = await _seedWallet(db, name: 'BCA');
      final now = _ts(2026, 5, 11);

      final id = await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              type: 'transfer',
              amount: 50000,
              walletId: walletA,
              occurredAt: now,
              createdAt: now,
              updatedAt: now,
              counterpartWalletId: Value(walletB),
            ),
          );
      final tx = await (db.select(db.transactions)..where((t) => t.id.equals(id))).getSingle();
      expect(tx.type, 'transfer');
      expect(tx.counterpartWalletId, walletB);
      expect(tx.categoryId, isNull);
    });

    test('M:N transaction_tags + cascade delete', () async {
      final walletId = await _seedWallet(db);
      final now = _ts(2026, 5, 11);
      final tagA = await db.into(db.tags).insert(TagsCompanion.insert(name: 'penting', createdAt: now));
      final tagB = await db.into(db.tags).insert(TagsCompanion.insert(name: 'bulanan', createdAt: now));

      final txId = await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              type: 'expense',
              amount: 50000,
              walletId: walletId,
              occurredAt: now,
              createdAt: now,
              updatedAt: now,
            ),
          );

      await db.into(db.transactionTags).insert(
            TransactionTagsCompanion.insert(transactionId: txId, tagId: tagA),
          );
      await db.into(db.transactionTags).insert(
            TransactionTagsCompanion.insert(transactionId: txId, tagId: tagB),
          );

      var rows = await db.select(db.transactionTags).get();
      expect(rows.length, 2);

      await (db.delete(db.transactions)..where((t) => t.id.equals(txId))).go();
      rows = await db.select(db.transactionTags).get();
      expect(rows, isEmpty, reason: 'ON DELETE CASCADE should clear M:N rows');
    });
  });

  group('Indexes (created in migration)', () {
    test('indexes registered after onCreate', () async {
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_tx_%'",
          )
          .get();
      final names = rows.map((r) => r.data['name'] as String).toSet();
      expect(names, containsAll(<String>{
        'idx_tx_occurred_at',
        'idx_tx_wallet',
        'idx_tx_category',
        'idx_tx_type',
      }));
    });
  });
}

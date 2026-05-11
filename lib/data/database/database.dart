import 'package:drift/drift.dart';

import 'tables/categories.dart';
import 'tables/settings.dart';
import 'tables/tags.dart';
import 'tables/transaction_tags.dart';
import 'tables/transactions.dart';
import 'tables/wallets.dart';

export 'tables/categories.dart';
export 'tables/settings.dart';
export 'tables/tags.dart';
export 'tables/transaction_tags.dart';
export 'tables/transactions.dart';
export 'tables/wallets.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Wallets, Categories, Tags, Transactions, TransactionTags, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes(m);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(wallets, wallets.defaultCategoryId);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexes(Migrator m) async {
    await m.database.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_occurred_at ON transactions(occurred_at DESC)',
    );
    await m.database.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_wallet ON transactions(wallet_id, occurred_at DESC)',
    );
    await m.database.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_category ON transactions(category_id, occurred_at DESC)',
    );
    await m.database.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_tx_type ON transactions(type, occurred_at DESC)',
    );
  }
}

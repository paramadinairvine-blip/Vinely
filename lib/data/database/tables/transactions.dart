import 'package:drift/drift.dart';

import 'categories.dart';
import 'wallets.dart';

@DataClassName('Transaction')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get currency => text().withDefault(const Constant('IDR'))();
  @ReferenceName('walletTransactions')
  IntColumn get walletId => integer().references(Wallets, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id, onDelete: KeyAction.setNull)();
  @ReferenceName('counterpartTransactions')
  IntColumn get counterpartWalletId => integer().nullable().references(Wallets, #id)();
  TextColumn get merchant => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get timezone => text().withDefault(const Constant('Asia/Jakarta'))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get receiptPath => text().nullable()();
  BoolColumn get isUncategorized => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

import 'package:drift/drift.dart';

@DataClassName('Pocket')
class Pockets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  IntColumn get color => integer().nullable()();
  /// Optional saving goal in cents. When set, UI shows progress bar.
  IntColumn get targetAmount => integer().nullable()();
  /// Current accumulated amount in cents. User-adjusted, NOT wallet-derived.
  IntColumn get currentAmount => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

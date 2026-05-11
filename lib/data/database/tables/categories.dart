import 'package:drift/drift.dart';

@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();
  // Self-reference for nested subcategory (P2). Drift forbids self-ref via
  // .references(); customConstraint preserved here intentionally.
  IntColumn get parentId =>
      integer().nullable().customConstraint('NULL REFERENCES categories(id) ON DELETE SET NULL')();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

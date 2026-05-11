import 'package:drift/drift.dart';

@DataClassName('Tag')
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 32).unique()();
  IntColumn get color => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

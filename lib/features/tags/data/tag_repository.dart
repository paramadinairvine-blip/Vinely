import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class TagRepository {
  TagRepository(this._db);
  final AppDatabase _db;

  Stream<List<Tag>> watchAll() {
    return (_db.select(_db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Future<int> insert(String name, {int? colorValue}) {
    return _db.into(_db.tags).insert(
          TagsCompanion.insert(
            name: name,
            createdAt: DateTime.now().toUtc(),
            color: Value(colorValue),
          ),
        );
  }

  Future<int> deleteById(int id) {
    return (_db.delete(_db.tags)..where((t) => t.id.equals(id))).go();
  }
}

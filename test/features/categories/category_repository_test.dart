import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/categories/data/category_repository.dart';
import 'package:vinely/features/categories/data/default_categories.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = CategoryRepository(db);
  });
  tearDown(() async => db.close());

  test('seedDefaultsIfEmpty inserts 9 defaults on empty DB', () async {
    final inserted = await repo.seedDefaultsIfEmpty();
    expect(inserted, defaultCategories.length);
    final after = await repo.listActive();
    expect(after.length, defaultCategories.length);
    expect(after.first.name, defaultCategories.first.name);
  });

  test('seedDefaultsIfEmpty is idempotent', () async {
    await repo.seedDefaultsIfEmpty();
    final second = await repo.seedDefaultsIfEmpty();
    expect(second, 0);
    final after = await repo.listActive();
    expect(after.length, defaultCategories.length);
  });

  test('insert + deactivate removes from active list', () async {
    final id = await repo.insert(name: 'Custom A', colorValue: 0xFFAAAAAA);
    var active = await repo.listActive();
    expect(active.where((c) => c.id == id).length, 1);
    await repo.deactivate(id);
    active = await repo.listActive();
    expect(active.where((c) => c.id == id).length, 0);
  });

  test('default categories includes Indonesia-relevant names', () {
    final names = defaultCategories.map((c) => c.name).toSet();
    expect(names, containsAll(<String>{
      'Makan & Minum', 'Transport', 'Tagihan', 'Hiburan', 'Lainnya',
    }));
  });
}

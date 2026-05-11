import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/wallets/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late WalletRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = WalletRepository(db);
  });

  tearDown(() async => db.close());

  test('addInitialWallets inserts each row and returns IDs', () async {
    final ids = await repo.addInitialWallets(const [
      NewWallet(name: 'Cash', type: 'cash', initialBalanceCents: 0),
      NewWallet(name: 'BCA', type: 'bank', initialBalanceCents: 500000),
    ]);
    expect(ids.length, 2);
    final all = await repo.listAll();
    expect(all.map((w) => w.name), ['Cash', 'BCA']);
    expect(all.where((w) => w.name == 'BCA').single.initialBalance, 500000);
  });

  test('listAll filters isActive=true by default seed', () async {
    await repo.addInitialWallets(const [
      NewWallet(name: 'Cash', type: 'cash', initialBalanceCents: 0),
    ]);
    final all = await repo.listAll();
    expect(all.length, 1);
    expect(all.single.isActive, isTrue);
  });

  test('watchActive emits inserts', () async {
    final stream = repo.watchActive();
    final first = stream.first;
    await repo.addInitialWallets(const [
      NewWallet(name: 'GoPay', type: 'ewallet', initialBalanceCents: 12345),
    ]);
    final wallets = await first;
    expect(wallets.map((w) => w.name), contains('GoPay'));
  });
}

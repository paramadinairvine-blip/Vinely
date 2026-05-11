import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/transactions/data/transaction_repository.dart';
import 'package:vinely/features/wallets/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository txRepo;
  late WalletRepository walletRepo;
  late int walletId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    txRepo = TransactionRepository(db);
    walletRepo = WalletRepository(db);
    final ids = await walletRepo.addInitialWallets(const [
      NewWallet(name: 'Cash', type: 'cash', initialBalanceCents: 0),
    ]);
    walletId = ids.first;
  });

  tearDown(() async => db.close());

  test('add expense transaction returns id, findById returns row', () async {
    final id = await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 25000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 11),
      merchant: 'kopi',
    ));
    final found = await txRepo.findById(id);
    expect(found, isNotNull);
    expect(found!.amount, 25000 * 100);
    expect(found.merchant, 'kopi');
  });

  test('sumExpenseInRange aggregates only expenses in window', () async {
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 10000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 5),
    ));
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 20000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 15),
    ));
    await txRepo.add(NewTransaction(
      type: 'income',
      amountCents: 50000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 10),
    ));
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 999 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 6, 1),
    ));

    final total = await txRepo.sumExpenseInRange(
      DateTime.utc(2026, 5, 1),
      DateTime.utc(2026, 6, 1),
    );
    expect(total, (10000 + 20000) * 100);
  });

  test('deleteById removes row', () async {
    final id = await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 1000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 11),
    ));
    expect(await txRepo.deleteById(id), isTrue);
    expect(await txRepo.findById(id), isNull);
  });

  test('watchRecent streams in occurredAt DESC', () async {
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 1000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 1),
    ));
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 2000 * 100,
      walletId: walletId,
      occurredAt: DateTime.utc(2026, 5, 11),
    ));
    final list = await txRepo.watchRecent().first;
    expect(list.first.amount, 2000 * 100);
    expect(list.last.amount, 1000 * 100);
  });
}

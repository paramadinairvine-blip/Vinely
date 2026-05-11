import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/transactions/data/transaction_repository.dart';
import 'package:vinely/features/wallets/data/wallet_balance.dart';
import 'package:vinely/features/wallets/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late WalletRepository walletRepo;
  late TransactionRepository txRepo;
  late WalletBalanceCalculator calc;
  late int cashId;
  late int bcaId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    walletRepo = WalletRepository(db);
    txRepo = TransactionRepository(db);
    calc = WalletBalanceCalculator(db);
    final ids = await walletRepo.addInitialWallets(const [
      NewWallet(name: 'Cash', type: 'cash', initialBalanceCents: 100000 * 100),
      NewWallet(name: 'BCA', type: 'bank', initialBalanceCents: 500000 * 100),
    ]);
    cashId = ids[0];
    bcaId = ids[1];
  });

  tearDown(() async => db.close());

  test('balance with only initial balance', () async {
    expect(await calc.compute(cashId), 100000 * 100);
  });

  test('income increases balance', () async {
    await txRepo.add(NewTransaction(
      type: 'income',
      amountCents: 50000 * 100,
      walletId: cashId,
      occurredAt: DateTime.utc(2026, 5, 11),
    ));
    expect(await calc.compute(cashId), 150000 * 100);
  });

  test('expense decreases balance', () async {
    await txRepo.add(NewTransaction(
      type: 'expense',
      amountCents: 25000 * 100,
      walletId: cashId,
      occurredAt: DateTime.utc(2026, 5, 11),
    ));
    expect(await calc.compute(cashId), 75000 * 100);
  });

  test('transfer subtracts from source, adds to destination — no double count', () async {
    // Cash starts 100k, BCA starts 500k.
    await txRepo.add(NewTransaction(
      type: 'transfer',
      amountCents: 30000 * 100,
      walletId: cashId,
      counterpartWalletId: bcaId,
      occurredAt: DateTime.utc(2026, 5, 11),
    ));
    expect(await calc.compute(cashId), 70000 * 100, reason: 'Cash debits the 30k');
    expect(await calc.compute(bcaId), 530000 * 100, reason: 'BCA credits the 30k');
  });
}

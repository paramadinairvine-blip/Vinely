import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/wallets/application/wallet_wizard_controller.dart';
import 'package:vinely/features/wallets/data/wallet_repository.dart';

void main() {
  late AppDatabase db;
  late WalletRepository repo;
  late SharedPreferences prefs;
  late WalletWizardController controller;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WalletRepository(db);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    controller = WalletWizardController(repository: repo, prefs: prefs);
  });

  tearDown(() async => db.close());

  test('initial state has 10 inactive rows', () {
    expect(controller.state.rows.length, 10);
    expect(controller.state.activeCount, 0);
  });

  test('toggle flips active state', () {
    controller.toggle(0);
    expect(controller.state.rows[0].isActive, isTrue);
    controller.toggle(0);
    expect(controller.state.rows[0].isActive, isFalse);
  });

  test('updateBalance stores text', () {
    controller.updateBalance(0, '100000');
    expect(controller.state.rows[0].balanceText, '100000');
  });

  test('submit with no active wallets shows error and does not persist', () async {
    await controller.submit();
    expect(controller.state.errorMessage, contains('minimal'));
    final wallets = await repo.listAll();
    expect(wallets, isEmpty);
    expect(prefs.getBool(kWalletWizardSeenKey), isNot(true));
  });

  test('submit with active wallets persists rows and sets seen flag', () async {
    controller.toggle(0); // Cash
    controller.updateBalance(0, '100.000');
    controller.toggle(1); // BCA
    await controller.submit();
    expect(controller.state.isComplete, isTrue);
    final wallets = await repo.listAll();
    expect(wallets.length, 2);
    final cash = wallets.firstWhere((w) => w.name == 'Cash');
    expect(cash.initialBalance, 100000 * 100); // 100k rupiah → 10_000_000 cents
    expect(prefs.getBool(kWalletWizardSeenKey), isTrue);
  });

  test('skip sets seen flag and does not persist anything', () async {
    await controller.skip();
    expect(controller.state.isComplete, isTrue);
    expect(prefs.getBool(kWalletWizardSeenKey), isTrue);
    final wallets = await repo.listAll();
    expect(wallets, isEmpty);
  });

  test('parseRupiahToCents strips dots and converts to cents', () {
    expect(parseRupiahToCents(''), 0);
    expect(parseRupiahToCents('abc'), 0);
    expect(parseRupiahToCents('100'), 10000);
    expect(parseRupiahToCents('100.000'), 10000000);
    expect(parseRupiahToCents('Rp 1.234'), 123400);
  });
}


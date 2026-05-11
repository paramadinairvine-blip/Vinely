import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database_provider.dart';
import '../../../data/database/database.dart';
import '../data/wallet_balance.dart';
import '../data/wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return WalletRepository(db);
});

final walletBalanceCalculatorProvider = Provider<WalletBalanceCalculator>((ref) {
  return WalletBalanceCalculator(ref.watch(appDatabaseProvider));
});

final activeWalletsProvider = StreamProvider<List<Wallet>>((ref) {
  final repo = ref.watch(walletRepositoryProvider);
  return repo.watchActive();
});

final walletBalanceProvider = FutureProvider.family<int, int>((ref, walletId) {
  // Re-evaluate when transactions change.
  ref.watch(activeWalletsProvider);
  return ref.watch(walletBalanceCalculatorProvider).compute(walletId);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database_provider.dart';
import '../../../data/database/database.dart';
import '../data/pocket_repository.dart';

final pocketRepositoryProvider = Provider<PocketRepository>((ref) {
  return PocketRepository(ref.watch(appDatabaseProvider));
});

final activePocketsProvider = StreamProvider<List<Pocket>>((ref) {
  return ref.watch(pocketRepositoryProvider).watchActive();
});

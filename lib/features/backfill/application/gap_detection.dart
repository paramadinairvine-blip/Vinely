import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/database/app_database_provider.dart';
import '../../../data/database/database.dart';
import '../../lock/application/app_lock_state.dart';

const String kBannerDismissedDateKey = 'vinely.backfill.banner_dismissed_yyyymmdd';
const String kAcknowledgedRangeKey = 'vinely.backfill.acknowledged_ranges';
const int kGapThresholdDays = 2;

class GapInfo {
  const GapInfo({required this.startDate, required this.endDate, required this.dayCount});
  final DateTime startDate;
  final DateTime endDate;
  final int dayCount;
}

class GapDetector {
  GapDetector(this._db);
  final AppDatabase _db;

  /// Returns a gap when:
  ///  - there's at least one prior transaction, AND
  ///  - days between last `occurredAt` and today >= [kGapThresholdDays].
  Future<GapInfo?> detect({DateTime? today}) async {
    final now = (today ?? DateTime.now()).toUtc();
    final row = await _db.customSelect(
      'SELECT MAX(occurred_at) AS last FROM transactions WHERE type != \'transfer\'',
    ).getSingleOrNull();
    if (row == null) return null;
    final raw = row.data['last'];
    if (raw == null) return null;
    final lastEpochSec = raw as int;
    final last = DateTime.fromMillisecondsSinceEpoch(lastEpochSec * 1000, isUtc: true);
    final lastDay = DateTime.utc(last.year, last.month, last.day);
    final today2 = DateTime.utc(now.year, now.month, now.day);
    final diff = today2.difference(lastDay).inDays;
    if (diff < kGapThresholdDays) return null;
    return GapInfo(
      startDate: lastDay.add(const Duration(days: 1)),
      endDate: today2.subtract(const Duration(days: 1)),
      dayCount: diff - 1,
    );
  }
}

final gapDetectorProvider = Provider<GapDetector>((ref) {
  return GapDetector(ref.watch(appDatabaseProvider));
});

final gapInfoProvider = FutureProvider<GapInfo?>((ref) async {
  return ref.watch(gapDetectorProvider).detect();
});

/// True when a gap exists AND user hasn't dismissed the banner today AND the
/// range hasn't been acknowledged via "tandai tidak tercatat".
final shouldShowBackfillBannerProvider = FutureProvider<GapInfo?>((ref) async {
  final gap = await ref.watch(gapInfoProvider.future);
  if (gap == null) return null;
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  final today = DateTime.now().toUtc();
  final todayKey = '${today.year}-${today.month}-${today.day}';
  final dismissed = prefs.getString(kBannerDismissedDateKey);
  if (dismissed == todayKey) return null;
  final acknowledged = prefs.getStringList(kAcknowledgedRangeKey) ?? const <String>[];
  final rangeKey = '${gap.startDate.toIso8601String()}|${gap.endDate.toIso8601String()}';
  if (acknowledged.contains(rangeKey)) return null;
  return gap;
});

Future<void> dismissBackfillBanner(SharedPreferences prefs) async {
  final today = DateTime.now().toUtc();
  await prefs.setString(kBannerDismissedDateKey, '${today.year}-${today.month}-${today.day}');
}

Future<void> acknowledgeGap(SharedPreferences prefs, GapInfo gap) async {
  final existing = prefs.getStringList(kAcknowledgedRangeKey) ?? const <String>[];
  final rangeKey = '${gap.startDate.toIso8601String()}|${gap.endDate.toIso8601String()}';
  if (existing.contains(rangeKey)) return;
  await prefs.setStringList(kAcknowledgedRangeKey, [...existing, rangeKey]);
}

import 'package:flutter/foundation.dart';

import '../../../data/database/database.dart';

/// Result of matching a merchant query against transaction history.
@immutable
class Suggestion {
  const Suggestion({
    required this.categoryId,
    required this.walletId,
    required this.confidence,
    required this.sampleSize,
  });

  /// Most-frequent category for the merchant key, or null if no usable history.
  final int? categoryId;

  /// Most-frequent wallet for the merchant key, or null.
  final int? walletId;

  /// 0..100. Confidence = top-category-share = round(top_count / merged.length * 100).
  /// Returns 0 when total < kMinHistorySamples (story 2.6 AC: ≥10 transactions).
  final int confidence;
  final int sampleSize;

  bool get hasSignal =>
      sampleSize >= kMinHistorySamples && categoryId != null;

  static const Suggestion none = Suggestion(
    categoryId: null,
    walletId: null,
    confidence: 0,
    sampleSize: 0,
  );
}

/// AC4: "ML model produces best guess and confidence rating ≥ threshold,
/// otherwise leaves fields empty (no sugar-coating)". 10 = MVP threshold per
/// PRD; lower numbers are noise.
const int kMinHistorySamples = 10;

/// Confidence threshold below which we treat the result as "no signal".
const int kMinConfidence = 50;

class SuggestionEngine {
  SuggestionEngine(this._history);

  /// All transactions to consider — typically the last N from the repo.
  /// Order doesn't matter; the engine builds frequency tables on the fly.
  final List<Transaction> _history;

  /// Normalize a merchant string: lower-case, trim, collapse internal
  /// whitespace, strip trailing punctuation. Keeps unicode letters as-is.
  static String _normalize(String raw) {
    return raw
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[.,;:!?]+$'), '');
  }

  /// Lookup the best (categoryId, walletId) for a merchant query.
  /// Returns [Suggestion.none] when no usable history exists.
  Suggestion suggestFor(String? merchantQuery) {
    if (merchantQuery == null || merchantQuery.trim().isEmpty) {
      return Suggestion.none;
    }
    final key = _normalize(merchantQuery);
    if (key.isEmpty) return Suggestion.none;

    // Bucket transactions by their normalized merchant, then choose the
    // bucket whose key is a prefix-match of the query (or vice versa).
    final byMerchant = <String, List<Transaction>>{};
    for (final t in _history) {
      final m = t.merchant;
      if (m == null) continue;
      final norm = _normalize(m);
      if (norm.isEmpty) continue;
      (byMerchant[norm] ??= <Transaction>[]).add(t);
    }

    final candidates = byMerchant.entries.where((e) {
      // Match when either side contains the other, lets "starbucks margocity"
      // match the bucket "starbucks" and vice versa.
      return e.key == key || e.key.contains(key) || key.contains(e.key);
    }).toList();

    if (candidates.isEmpty) return Suggestion.none;

    // Merge all matching buckets into a single sample set.
    final merged = <Transaction>[];
    for (final c in candidates) {
      merged.addAll(c.value);
    }
    if (merged.length < kMinHistorySamples) {
      return Suggestion(
        categoryId: null,
        walletId: null,
        confidence: 0,
        sampleSize: merged.length,
      );
    }

    final catCounts = <int, int>{};
    final walletCounts = <int, int>{};
    for (final t in merged) {
      final c = t.categoryId;
      if (c != null) catCounts[c] = (catCounts[c] ?? 0) + 1;
      walletCounts[t.walletId] = (walletCounts[t.walletId] ?? 0) + 1;
    }

    int? topCat;
    var topCatN = 0;
    catCounts.forEach((k, v) {
      if (v > topCatN) {
        topCat = k;
        topCatN = v;
      }
    });

    int? topWallet;
    var topWalletN = 0;
    walletCounts.forEach((k, v) {
      if (v > topWalletN) {
        topWallet = k;
        topWalletN = v;
      }
    });

    // Confidence = top-category share (0..100). Wallet is secondary signal —
    // we always carry the most-used wallet but the confidence is anchored to
    // the category vote since that's what the UI uses for the chip.
    final share = topCat == null
        ? 0
        : ((topCatN / merged.length) * 100).round();

    return Suggestion(
      categoryId: share >= kMinConfidence ? topCat : null,
      walletId: topWallet,
      confidence: share,
      sampleSize: merged.length,
    );
  }
}

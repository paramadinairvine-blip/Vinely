import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/capture/domain/suggestion_engine.dart';

Transaction _tx({
  required int id,
  required String merchant,
  int? categoryId,
  int walletId = 1,
}) {
  return Transaction(
    id: id,
    type: 'expense',
    amount: 10000 * 100,
    currency: 'IDR',
    walletId: walletId,
    categoryId: categoryId,
    merchant: merchant,
    occurredAt: DateTime.utc(2026, 5, 1).add(Duration(days: id)),
    timezone: 'Asia/Jakarta',
    source: 'manual',
    isUncategorized: categoryId == null,
    createdAt: DateTime.utc(2026, 5, 1).add(Duration(days: id)),
    updatedAt: DateTime.utc(2026, 5, 1).add(Duration(days: id)),
  );
}

void main() {
  test('null / empty query returns Suggestion.none', () {
    final eng = SuggestionEngine(const []);
    expect(eng.suggestFor(null).hasSignal, isFalse);
    expect(eng.suggestFor('').hasSignal, isFalse);
    expect(eng.suggestFor('   ').hasSignal, isFalse);
  });

  test('below sample threshold returns no signal', () {
    final history = [
      for (var i = 0; i < 5; i++)
        _tx(id: i, merchant: 'Starbucks', categoryId: 1),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('Starbucks');
    expect(s.sampleSize, 5);
    expect(s.hasSignal, isFalse);
    expect(s.categoryId, isNull);
  });

  test('exact match with ≥10 samples returns top category + wallet', () {
    final history = [
      for (var i = 0; i < 10; i++)
        _tx(id: i, merchant: 'Starbucks', categoryId: 7, walletId: 2),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('Starbucks');
    expect(s.hasSignal, isTrue);
    expect(s.categoryId, 7);
    expect(s.walletId, 2);
    expect(s.confidence, 100);
  });

  test('mixed merchants vote — winner has majority share', () {
    final history = <Transaction>[
      // 8 expense at Gojek with category 3 (Transport)
      for (var i = 0; i < 8; i++) _tx(id: i, merchant: 'Gojek', categoryId: 3),
      // 2 expense at Gojek mis-categorized as Makanan (cat 1)
      for (var i = 8; i < 10; i++) _tx(id: i, merchant: 'Gojek', categoryId: 1),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('Gojek');
    expect(s.sampleSize, 10);
    expect(s.categoryId, 3);
    expect(s.confidence, 80);
  });

  test('case + whitespace insensitive matching', () {
    final history = [
      for (var i = 0; i < 10; i++)
        _tx(id: i, merchant: '  Starbucks  ', categoryId: 7),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('STARBUCKS');
    expect(s.hasSignal, isTrue);
    expect(s.categoryId, 7);
  });

  test('prefix containment: "starbucks margocity" hits "starbucks" bucket', () {
    final history = [
      for (var i = 0; i < 10; i++)
        _tx(id: i, merchant: 'starbucks', categoryId: 7),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('starbucks margocity');
    expect(s.hasSignal, isTrue);
    expect(s.categoryId, 7);
  });

  test('confidence below threshold drops the category (no sugar-coating)', () {
    // 3 ways tied 4-3-3 → top is 40% which is below kMinConfidence (50).
    final history = <Transaction>[
      for (var i = 0; i < 4; i++) _tx(id: i, merchant: 'X', categoryId: 1),
      for (var i = 4; i < 7; i++) _tx(id: i, merchant: 'X', categoryId: 2),
      for (var i = 7; i < 10; i++) _tx(id: i, merchant: 'X', categoryId: 3),
    ];
    final eng = SuggestionEngine(history);
    final s = eng.suggestFor('X');
    expect(s.sampleSize, 10);
    // Wallet still surfaces (always-winner because every tx shared walletId=1)
    // but category does not — sample-size is met but confidence isn't.
    expect(s.categoryId, isNull);
    expect(s.walletId, 1);
    expect(s.confidence, 40);
    expect(s.hasSignal, isFalse);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/features/wallets/data/default_wallets.dart';

void main() {
  test('exactly 10 default Indonesia wallets', () {
    expect(defaultIndonesiaWallets.length, 10);
  });

  test('expected names present', () {
    final names = defaultIndonesiaWallets.map((w) => w.name).toSet();
    expect(names, containsAll(<String>{
      'Cash', 'BCA', 'BRI', 'Mandiri', 'BNI',
      'GoPay', 'OVO', 'DANA', 'ShopeePay', 'Kartu Kredit',
    }));
  });

  test('types match schema enum', () {
    final allowedTypes = <String>{'cash', 'bank', 'ewallet', 'credit_card'};
    for (final w in defaultIndonesiaWallets) {
      expect(allowedTypes.contains(w.type), isTrue, reason: w.name);
    }
  });

  test('one cash, four banks, four ewallets, one credit_card', () {
    int countOf(String t) => defaultIndonesiaWallets.where((w) => w.type == t).length;
    expect(countOf('cash'), 1);
    expect(countOf('bank'), 4);
    expect(countOf('ewallet'), 4);
    expect(countOf('credit_card'), 1);
  });
}

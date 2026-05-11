import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/features/capture/domain/nl_parser.dart';

void main() {
  const p = NLParser();

  group('Amount formats', () {
    test('25rb → 25000', () {
      expect(p.parse('kopi 25rb').amountCents, 25000 * 100);
    });
    test('25k → 25000', () {
      expect(p.parse('kopi 25k').amountCents, 25000 * 100);
    });
    test('25.000 → 25000', () {
      expect(p.parse('kopi 25.000').amountCents, 25000 * 100);
    });
    test('25000 → 25000', () {
      expect(p.parse('kopi 25000').amountCents, 25000 * 100);
    });
    test('1jt → 1000000', () {
      expect(p.parse('sewa 1jt').amountCents, 1000000 * 100);
    });
    test('1,5jt → 1500000 (decimal comma)', () {
      expect(p.parse('sewa 1,5jt').amountCents, 1500000 * 100);
    });
    test('1.5jt → 1500000 (decimal dot)', () {
      expect(p.parse('sewa 1.5jt').amountCents, 1500000 * 100);
    });
    test('Rp 100.000 prefix', () {
      expect(p.parse('Rp 100.000 belanja').amountCents, 100000 * 100);
    });
    test('Last amount wins', () {
      expect(p.parse('25rb dan 50rb').amountCents, 50000 * 100);
    });
    test('Empty input → no amount', () {
      expect(p.parse('').amountCents, isNull);
    });
    test('No amount in text → null', () {
      expect(p.parse('hanya cerita').amountCents, isNull);
    });
  });

  group('Type detection', () {
    test('expense default', () {
      expect(p.parse('kopi 25rb').type, 'expense');
    });
    test('transfer keyword', () {
      expect(p.parse('transfer 100rb ke bca').type, 'transfer');
    });
    test('income keyword "gaji"', () {
      expect(p.parse('gaji 5jt').type, 'income');
    });
    test('income keyword "thr"', () {
      expect(p.parse('thr 2jt').type, 'income');
    });
  });

  group('Category hint', () {
    test('kopi → Makan & Minum', () {
      expect(p.parse('kopi 25rb').categoryHint, 'Makan & Minum');
    });
    test('bensin → Transport', () {
      expect(p.parse('bensin 100rb').categoryHint, 'Transport');
    });
    test('listrik → Tagihan', () {
      expect(p.parse('listrik 200rb').categoryHint, 'Tagihan');
    });
    test('netflix → Hiburan', () {
      expect(p.parse('netflix 65rb').categoryHint, 'Hiburan');
    });
    test('no match → null', () {
      expect(p.parse('xyz 10rb').categoryHint, isNull);
    });
  });

  group('Merchant extraction', () {
    test('cleans amount and Rp prefix', () {
      expect(p.parse('Rp 25rb kopi').merchant, 'kopi');
    });
    test('keeps non-amount tokens', () {
      expect(p.parse('makan siang warteg 30rb').merchant, contains('warteg'));
    });
  });

  group('Accuracy benchmark (≥85% per AC)', () {
    // 100 representative Indonesian phrases.
    final cases = <(String, int)>[
      ('kopi 25rb', 25000),
      ('kopi 25k', 25000),
      ('kopi 25.000', 25000),
      ('makan siang 30rb', 30000),
      ('grab 15rb', 15000),
      ('gojek 12rb', 12000),
      ('parkir 5rb', 5000),
      ('bensin 50rb', 50000),
      ('listrik 200rb', 200000),
      ('wifi 350rb', 350000),
      ('pulsa 50rb', 50000),
      ('netflix 65rb', 65000),
      ('spotify 49rb', 49000),
      ('belanja 100rb', 100000),
      ('indomaret 50rb', 50000),
      ('alfamart 75rb', 75000),
      ('shopee 250rb', 250000),
      ('tokopedia 500rb', 500000),
      ('gofood 35rb', 35000),
      ('grabfood 45rb', 45000),
      ('starbucks 60rb', 60000),
      ('kfc 75rb', 75000),
      ('mcd 65rb', 65000),
      ('warteg 25rb', 25000),
      ('bakso 20rb', 20000),
      ('sate 50rb', 50000),
      ('nasi padang 30rb', 30000),
      ('jus 15rb', 15000),
      ('teh 10rb', 10000),
      ('snack 8rb', 8000),
      ('pizza 150rb', 150000),
      ('sushi 200rb', 200000),
      ('sewa 1jt', 1000000),
      ('sewa kos 1,5jt', 1500000),
      ('gaji 5jt', 5000000),
      ('bonus 2jt', 2000000),
      ('thr 3jt', 3000000),
      ('freelance 4jt', 4000000),
      ('honor 1,5jt', 1500000),
      ('komisi 500rb', 500000),
      ('transfer 100rb', 100000),
      ('tf 200rb', 200000),
      ('iuran 50rb', 50000),
      ('pdam 75rb', 75000),
      ('pln 200rb', 200000),
      ('indihome 350rb', 350000),
      ('cinema 50rb', 50000),
      ('bioskop 45rb', 45000),
      ('nonton 50rb', 50000),
      ('konser 500rb', 500000),
      ('tiket 100rb', 100000),
      ('apotek 75rb', 75000),
      ('obat 50rb', 50000),
      ('dokter 200rb', 200000),
      ('vitamin 100rb', 100000),
      ('rs 500rb', 500000),
      ('klinik 250rb', 250000),
      ('lab 300rb', 300000),
      ('baju 200rb', 200000),
      ('sepatu 500rb', 500000),
      ('tas 1jt', 1000000),
      ('kaos 75rb', 75000),
      ('celana 250rb', 250000),
      ('jaket 400rb', 400000),
      ('pasar 100rb', 100000),
      ('sayur 50rb', 50000),
      ('beras 75rb', 75000),
      ('minyak 30rb', 30000),
      ('gula 15rb', 15000),
      ('telur 25rb', 25000),
      ('Rp 100.000 belanja', 100000),
      ('100.000 belanja', 100000),
      ('belanja 100000', 100000),
      ('kopi 5k', 5000),
      ('grab 25k', 25000),
      ('transport 50k', 50000),
      ('sewa 2jt', 2000000),
      ('motor 1,2jt', 1200000),
      ('beli laptop 8jt', 8000000),
      ('beli hp 4,5jt', 4500000),
      ('mie 12rb', 12000),
      ('es teh 8rb', 8000),
      ('warung 25rb', 25000),
      ('cafe 80rb', 80000),
      ('resto 200rb', 200000),
      ('kereta 50rb', 50000),
      ('krl 5rb', 5000),
      ('mrt 14rb', 14000),
      ('busway 3500', 3500),
      ('tol 30rb', 30000),
      ('ojek 15rb', 15000),
      ('taksi 50rb', 50000),
      ('token 100rb', 100000),
      ('pulsa 100rb', 100000),
      ('youtube 50rb', 50000),
      ('game 100rb', 100000),
      ('steam 200rb', 200000),
      ('lazada 300rb', 300000),
      ('blibli 250rb', 250000),
      ('shopeefood 25rb', 25000),
      ('supermarket 200rb', 200000),
      ('parkiran 5rb', 5000),
      ('pertalite 50rb', 50000),
      ('pertamax 75rb', 75000),
      ('bbm 100rb', 100000),
    ];

    test('parses amount correctly for ≥85% of cases', () {
      var pass = 0;
      final failures = <String>[];
      for (final c in cases) {
        final result = p.parse(c.$1);
        if (result.amountCents == c.$2 * 100) {
          pass++;
        } else {
          failures.add('${c.$1} → expected ${c.$2}, got ${(result.amountCents ?? 0) ~/ 100}');
        }
      }
      final accuracy = pass / cases.length;
      expect(
        accuracy,
        greaterThanOrEqualTo(0.85),
        reason: 'Accuracy ${(accuracy * 100).toStringAsFixed(1)}%. '
            'Failures (${failures.length}):\n${failures.take(10).join("\n")}',
      );
    });
  });
}

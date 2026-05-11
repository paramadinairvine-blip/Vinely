import 'parsed_transaction.dart';

const Map<String, int> _suffixMultipliers = {
  'rb': 1000,
  'ribu': 1000,
  'k': 1000,
  'jt': 1000000,
  'juta': 1000000,
  'm': 1000000,
};

const Map<String, List<String>> _categoryKeywords = {
  'Makan & Minum': [
    'kopi', 'makan', 'lunch', 'dinner', 'snack', 'mie', 'nasi', 'es', 'teh',
    'gofood', 'grabfood', 'shopeefood', 'kfc', 'mcd', 'starbucks', 'warung',
    'resto', 'cafe', 'bakso', 'sate', 'soto', 'jus', 'pizza', 'sushi',
  ],
  'Transport': [
    'bensin', 'grab', 'gojek', 'parkir', 'tol', 'uber', 'ojek', 'taksi',
    'bbm', 'pertalite', 'pertamax', 'parkiran', 'kereta', 'krl', 'mrt', 'busway',
  ],
  'Shopping': [
    'baju', 'sepatu', 'tas', 'shop', 'tokopedia', 'shopee', 'lazada', 'blibli',
    'belanja', 'jaket', 'celana', 'kaos',
  ],
  'Tagihan': [
    'listrik', 'air', 'wifi', 'pulsa', 'token', 'iuran', 'pdam', 'pln',
    'internet', 'indihome',
  ],
  'Hiburan': [
    'nonton', 'cinema', 'bioskop', 'spotify', 'netflix', 'youtube', 'game',
    'steam', 'konser', 'tiket',
  ],
  'Kesehatan': [
    'dokter', 'rs', 'apotek', 'obat', 'vitamin', 'klinik', 'lab',
  ],
  'Belanja Bulanan': [
    'indomaret', 'alfamart', 'supermarket', 'pasar', 'sayur', 'beras',
    'minyak', 'gula', 'telur',
  ],
};

const _incomeKeywords = <String>{
  'gaji', 'salary', 'income', 'freelance', 'honor', 'bonus', 'thr', 'komisi',
  'dividen', 'royalti', 'transfer masuk', 'masuk', 'income:', '+',
};

const _transferKeywords = <String>{
  'transfer ', 'tf ', 'pindah ', 'kirim ',
};

class NLParser {
  const NLParser();

  ParsedTransaction parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return ParsedTransaction(rawInput: input, type: 'expense', confidence: 0);
    }
    final lower = trimmed.toLowerCase();

    final type = _detectType(lower);
    final amount = _detectAmount(lower);
    final merchantAndHint = _detectMerchantAndHint(lower, amount);

    var confidence = 0;
    if (amount.amountCents != null) confidence += 60;
    if (merchantAndHint.categoryHint != null) confidence += 25;
    if (merchantAndHint.merchant != null && merchantAndHint.merchant!.isNotEmpty) {
      confidence += 15;
    }
    if (confidence > 100) confidence = 100;

    return ParsedTransaction(
      rawInput: input,
      type: type,
      amountCents: amount.amountCents,
      merchant: merchantAndHint.merchant,
      categoryHint: merchantAndHint.categoryHint,
      confidence: confidence,
    );
  }

  String _detectType(String lower) {
    for (final kw in _transferKeywords) {
      if (lower.contains(kw) || lower.startsWith(kw.trim())) return 'transfer';
    }
    for (final kw in _incomeKeywords) {
      if (lower.contains(kw)) return 'income';
    }
    return 'expense';
  }

  _AmountResult _detectAmount(String lower) {
    // Match Indonesian number formats. Examples:
    //   25, 25rb, 25k, 25.000, 25,000, 1jt, 1,5jt, 1.5jt
    // Strategy: scan tokens; pick the LAST one that resolves to a positive int.
    final tokenPattern = RegExp(
      r'(?:rp\s*)?'
      r'(\d{1,3}(?:[.,]\d{3})+|\d+(?:[.,]\d{1,3})?)'
      r'\s*(rb|ribu|k|jt|juta|m)?',
      caseSensitive: false,
    );

    int? best;
    int? bestStart;
    int? bestEnd;
    for (final match in tokenPattern.allMatches(lower)) {
      final numText = match.group(1) ?? '';
      final suffix = match.group(2)?.toLowerCase();
      final value = _parseAmountToken(numText, suffix);
      if (value == null || value <= 0) continue;
      // Always prefer the latest match.
      best = value;
      bestStart = match.start;
      bestEnd = match.end;
    }
    if (best == null) {
      return const _AmountResult();
    }
    return _AmountResult(amountCents: best * 100, start: bestStart, end: bestEnd);
  }

  int? _parseAmountToken(String numText, String? suffix) {
    final hasThousandsDots =
        RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(numText);
    final hasThousandsCommas =
        RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(numText);
    double? value;
    if (hasThousandsDots) {
      value = double.tryParse(numText.replaceAll('.', ''));
    } else if (hasThousandsCommas) {
      value = double.tryParse(numText.replaceAll(',', ''));
    } else if (numText.contains(',')) {
      // Decimal comma — convert to dot for parsing
      value = double.tryParse(numText.replaceAll(',', '.'));
    } else {
      value = double.tryParse(numText);
    }
    if (value == null) return null;
    final mult = suffix == null ? 1 : (_suffixMultipliers[suffix] ?? 1);
    return (value * mult).round();
  }

  _MerchantHint _detectMerchantAndHint(String lower, _AmountResult amount) {
    // Remove amount substring so it doesn't pollute merchant extraction.
    var rest = lower;
    if (amount.start != null && amount.end != null) {
      rest = lower.substring(0, amount.start!) + lower.substring(amount.end!);
    }
    rest = rest.replaceAll(RegExp(r'\brp\b', caseSensitive: false), '').trim();

    String? categoryHint;
    for (final entry in _categoryKeywords.entries) {
      for (final kw in entry.value) {
        if (RegExp(r'\b' + RegExp.escape(kw) + r'\b').hasMatch(rest)) {
          categoryHint = entry.key;
          break;
        }
      }
      if (categoryHint != null) break;
    }

    final merchant = rest.replaceAll(RegExp(r'\s+'), ' ').trim();
    return _MerchantHint(
      merchant: merchant.isEmpty ? null : merchant,
      categoryHint: categoryHint,
    );
  }
}

class _AmountResult {
  const _AmountResult({this.amountCents, this.start, this.end});
  final int? amountCents;
  final int? start;
  final int? end;
}

class _MerchantHint {
  const _MerchantHint({this.merchant, this.categoryHint});
  final String? merchant;
  final String? categoryHint;
}

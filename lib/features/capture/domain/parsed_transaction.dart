import 'package:flutter/foundation.dart';

@immutable
class ParsedTransaction {
  const ParsedTransaction({
    required this.rawInput,
    required this.type,
    this.amountCents,
    this.merchant,
    this.categoryHint,
    this.confidence = 0,
  });

  final String rawInput;
  final String type; // 'expense' | 'income' | 'transfer'
  final int? amountCents;
  final String? merchant;
  final String? categoryHint;
  /// 0–100 — surfaced in UI to hint when the user should double-check.
  final int confidence;

  bool get hasAmount => amountCents != null && amountCents! > 0;

  ParsedTransaction copyWith({
    String? type,
    int? amountCents,
    String? merchant,
    String? categoryHint,
    int? confidence,
  }) {
    return ParsedTransaction(
      rawInput: rawInput,
      type: type ?? this.type,
      amountCents: amountCents ?? this.amountCents,
      merchant: merchant ?? this.merchant,
      categoryHint: categoryHint ?? this.categoryHint,
      confidence: confidence ?? this.confidence,
    );
  }
}

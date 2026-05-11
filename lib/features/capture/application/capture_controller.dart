import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/nl_parser.dart';
import '../domain/parsed_transaction.dart';

@immutable
class CaptureState {
  const CaptureState({
    this.rawInput = '',
    this.parsed,
  });

  final String rawInput;
  final ParsedTransaction? parsed;

  CaptureState copyWith({String? rawInput, ParsedTransaction? parsed}) {
    return CaptureState(
      rawInput: rawInput ?? this.rawInput,
      parsed: parsed ?? this.parsed,
    );
  }
}

class CaptureController extends StateNotifier<CaptureState> {
  CaptureController({NLParser? parser})
      : _parser = parser ?? const NLParser(),
        super(const CaptureState());

  final NLParser _parser;

  void update(String input) {
    final parsed = _parser.parse(input);
    state = state.copyWith(rawInput: input, parsed: parsed);
  }

  void clear() {
    state = const CaptureState();
  }
}

final captureControllerProvider =
    StateNotifierProvider.autoDispose<CaptureController, CaptureState>((ref) {
  return CaptureController();
});

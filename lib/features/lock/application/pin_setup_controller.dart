import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/pin_hasher.dart';
import '../../../data/security/salt_storage.dart';
import 'app_lock_state.dart';

const int kPinLength = 6;

enum PinSetupStage { entry, confirm }

@immutable
class PinSetupState {
  const PinSetupState({
    this.stage = PinSetupStage.entry,
    this.entered = '',
    this.firstPin,
    this.errorMessage,
    this.isSaving = false,
    this.isComplete = false,
  });

  final PinSetupStage stage;
  final String entered;
  final String? firstPin;
  final String? errorMessage;
  final bool isSaving;
  final bool isComplete;

  PinSetupState copyWith({
    PinSetupStage? stage,
    String? entered,
    Object? firstPin = _sentinel,
    Object? errorMessage = _sentinel,
    bool? isSaving,
    bool? isComplete,
  }) {
    return PinSetupState(
      stage: stage ?? this.stage,
      entered: entered ?? this.entered,
      firstPin:
          identical(firstPin, _sentinel) ? this.firstPin : firstPin as String?,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      isSaving: isSaving ?? this.isSaving,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

const Object _sentinel = Object();

class PinSetupController extends StateNotifier<PinSetupState> {
  PinSetupController(
    this._saltStorage, {
    PinHasher? hasher,
    this.onSetupComplete,
  })  : _hasher = hasher ?? const PinHasher(),
        super(const PinSetupState());

  final SaltStorage _saltStorage;
  final PinHasher _hasher;
  final VoidCallback? onSetupComplete;

  void appendDigit(int digit) {
    if (state.isSaving || state.isComplete) return;
    if (state.entered.length >= kPinLength) return;
    state = state.copyWith(
      entered: '${state.entered}$digit',
      errorMessage: null,
    );
    if (state.entered.length == kPinLength) {
      _onPinFull();
    }
  }

  void backspace() {
    if (state.entered.isEmpty) return;
    state = state.copyWith(
      entered: state.entered.substring(0, state.entered.length - 1),
      errorMessage: null,
    );
  }

  void resetEntry() {
    state = state.copyWith(entered: '', errorMessage: null);
  }

  Future<void> _onPinFull() async {
    if (state.stage == PinSetupStage.entry) {
      state = state.copyWith(
        firstPin: state.entered,
        entered: '',
        stage: PinSetupStage.confirm,
        errorMessage: null,
      );
      return;
    }

    final first = state.firstPin;
    if (first == null || first != state.entered) {
      state = state.copyWith(
        stage: PinSetupStage.entry,
        firstPin: null,
        entered: '',
        errorMessage: 'PIN tidak sama. Coba lagi.',
      );
      return;
    }

    await _persist(first);
  }

  Future<void> _persist(String pin) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final salt = await _saltStorage.ensureSalt();
      final hash = _hasher.hash(pin: pin, saltBase64: salt);
      await _saltStorage.writePinHashBase64(hash);
      state = state.copyWith(isSaving: false, isComplete: true);
      onSetupComplete?.call();
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        stage: PinSetupStage.entry,
        firstPin: null,
        entered: '',
        errorMessage: 'Gagal simpan PIN: $e',
      );
    }
  }
}

final pinSetupControllerProvider =
    StateNotifierProvider.autoDispose<PinSetupController, PinSetupState>((ref) {
  final saltAsync = ref.watch(saltStorageProvider);
  final salt = saltAsync.requireValue;
  return PinSetupController(
    salt,
    onSetupComplete: () {
      ref.read(appLockStatusProvider.notifier).markUnlocked();
    },
  );
});

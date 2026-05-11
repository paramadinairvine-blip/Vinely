import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../features/lock/application/app_lock_state.dart';
import '../data/default_wallets.dart';
import '../data/wallet_repository.dart';
import 'wallet_repository_provider.dart';

const String kWalletWizardSeenKey = 'vinely.onboarding.wallet_wizard_seen';

@immutable
class WalletWizardRow {
  const WalletWizardRow({
    required this.preset,
    required this.isActive,
    required this.balanceText,
  });

  final DefaultWallet preset;
  final bool isActive;
  final String balanceText;

  WalletWizardRow copyWith({bool? isActive, String? balanceText}) {
    return WalletWizardRow(
      preset: preset,
      isActive: isActive ?? this.isActive,
      balanceText: balanceText ?? this.balanceText,
    );
  }
}

@immutable
class WalletWizardState {
  const WalletWizardState({
    required this.rows,
    this.isSaving = false,
    this.errorMessage,
    this.isComplete = false,
  });

  final List<WalletWizardRow> rows;
  final bool isSaving;
  final String? errorMessage;
  final bool isComplete;

  int get activeCount => rows.where((r) => r.isActive).length;

  WalletWizardState copyWith({
    List<WalletWizardRow>? rows,
    bool? isSaving,
    Object? errorMessage = _sentinel,
    bool? isComplete,
  }) {
    return WalletWizardState(
      rows: rows ?? this.rows,
      isSaving: isSaving ?? this.isSaving,
      errorMessage:
          identical(errorMessage, _sentinel) ? this.errorMessage : errorMessage as String?,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

const Object _sentinel = Object();

int parseRupiahToCents(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  final rupiah = int.tryParse(digits) ?? 0;
  return rupiah * 100;
}

class WalletWizardController extends StateNotifier<WalletWizardState> {
  WalletWizardController({
    required WalletRepository repository,
    required SharedPreferences prefs,
    List<DefaultWallet> presets = defaultIndonesiaWallets,
  })  : _repository = repository,
        _prefs = prefs,
        super(WalletWizardState(
          rows: presets
              .map((p) => WalletWizardRow(preset: p, isActive: false, balanceText: ''))
              .toList(growable: false),
        ));

  final WalletRepository _repository;
  final SharedPreferences _prefs;

  void toggle(int index) {
    final next = List<WalletWizardRow>.from(state.rows);
    next[index] = next[index].copyWith(isActive: !next[index].isActive);
    state = state.copyWith(rows: next, errorMessage: null);
  }

  void updateBalance(int index, String text) {
    final next = List<WalletWizardRow>.from(state.rows);
    next[index] = next[index].copyWith(balanceText: text);
    state = state.copyWith(rows: next);
  }

  Future<void> skip() async {
    await _prefs.setBool(kWalletWizardSeenKey, true);
    state = state.copyWith(isComplete: true);
  }

  Future<void> submit() async {
    final active = state.rows.where((r) => r.isActive).toList();
    if (active.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Pilih minimal satu wallet, atau gunakan Skip.',
      );
      return;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      await _repository.addInitialWallets(active
          .map((r) => NewWallet(
                name: r.preset.name,
                type: r.preset.type,
                initialBalanceCents: parseRupiahToCents(r.balanceText),
                colorValue: r.preset.colorValue,
              ))
          .toList(growable: false));
      await _prefs.setBool(kWalletWizardSeenKey, true);
      state = state.copyWith(isSaving: false, isComplete: true);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Gagal simpan wallet: $e',
      );
    }
  }
}

final walletWizardSeenProvider = FutureProvider<bool>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return prefs.getBool(kWalletWizardSeenKey) ?? false;
});

final walletWizardControllerProvider = StateNotifierProvider.autoDispose<
    WalletWizardController, WalletWizardState>((ref) {
  final repo = ref.watch(walletRepositoryProvider);
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  final prefs = prefsAsync.requireValue;
  return WalletWizardController(repository: repo, prefs: prefs);
});

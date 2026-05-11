import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/data/security/salt_storage.dart';
import 'package:vinely/features/lock/application/pin_setup_controller.dart';

void main() {
  late SaltStorage saltStorage;
  late PinSetupController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    saltStorage = SaltStorage(prefs);
    controller = PinSetupController(saltStorage);
  });

  test('initial state is entry stage, empty', () {
    expect(controller.state.stage, PinSetupStage.entry);
    expect(controller.state.entered, '');
    expect(controller.state.firstPin, isNull);
    expect(controller.state.isComplete, isFalse);
  });

  test('entering 6 digits advances to confirm stage', () async {
    for (final d in [1, 2, 3, 4, 5, 6]) {
      controller.appendDigit(d);
    }
    // Allow microtasks (the async _onPinFull resolves)
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.stage, PinSetupStage.confirm);
    expect(controller.state.firstPin, '123456');
    expect(controller.state.entered, '');
  });

  test('matching confirm completes setup and stores hash', () async {
    for (final d in [1, 2, 3, 4, 5, 6]) {
      controller.appendDigit(d);
    }
    await Future<void>.delayed(Duration.zero);
    for (final d in [1, 2, 3, 4, 5, 6]) {
      controller.appendDigit(d);
    }
    // _persist is async; wait for completion.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(controller.state.isComplete, isTrue);
    expect(saltStorage.isPinSet, isTrue);
  });

  test('mismatched confirm resets to entry stage with error', () async {
    for (final d in [1, 2, 3, 4, 5, 6]) {
      controller.appendDigit(d);
    }
    await Future<void>.delayed(Duration.zero);
    for (final d in [6, 5, 4, 3, 2, 1]) {
      controller.appendDigit(d);
    }
    await Future<void>.delayed(Duration.zero);
    expect(controller.state.stage, PinSetupStage.entry);
    expect(controller.state.firstPin, isNull);
    expect(controller.state.errorMessage, contains('tidak sama'));
    expect(controller.state.isComplete, isFalse);
    expect(saltStorage.isPinSet, isFalse);
  });

  test('backspace removes last digit', () {
    controller.appendDigit(1);
    controller.appendDigit(2);
    controller.backspace();
    expect(controller.state.entered, '1');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/features/capture/application/capture_controller.dart';

void main() {
  late CaptureController controller;

  setUp(() => controller = CaptureController());

  test('initial state empty', () {
    expect(controller.state.rawInput, '');
    expect(controller.state.parsed, isNull);
  });

  test('update sets parsed result', () {
    controller.update('kopi 25rb');
    expect(controller.state.rawInput, 'kopi 25rb');
    expect(controller.state.parsed?.amountCents, 25000 * 100);
    expect(controller.state.parsed?.categoryHint, 'Makan & Minum');
  });

  test('clear resets state', () {
    controller.update('kopi 25rb');
    controller.clear();
    expect(controller.state.rawInput, '');
    expect(controller.state.parsed, isNull);
  });
}

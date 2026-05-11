import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/app/app.dart';

void main() {
  testWidgets('Hello Vinely renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: VinelyApp(useGoogleFonts: false)),
    );

    expect(find.text('Hello Vinely'), findsOneWidget);
    expect(find.text('Catat keuangan, tanpa drama.'), findsOneWidget);
  });
}

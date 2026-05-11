import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/app/app.dart';

void main() {
  setUp(() {
    // Fresh-user state — no PIN persisted.
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('fresh-user smoke: WelcomeScreen renders on app launch', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: VinelyApp(useGoogleFonts: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vinely'), findsWidgets);
    expect(find.text('Mulai dari HP ini saja'), findsOneWidget);
  });
}

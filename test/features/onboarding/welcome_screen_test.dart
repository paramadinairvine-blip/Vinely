import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/app/theme/theme.dart';
import 'package:vinely/features/onboarding/presentation/welcome_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      child: MaterialApp(
        theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
        home: child,
      ),
    );
  }

  testWidgets('renders heading, paragraph, and CTA — no signup fields', (tester) async {
    await tester.pumpWidget(wrap(const WelcomeScreen()));

    expect(find.text('Vinely'), findsOneWidget);
    expect(
      find.textContaining('Vinely bantu kamu lihat kemana uang pergi'),
      findsOneWidget,
    );
    expect(find.text('Mulai dari HP ini saja'), findsOneWidget);
    expect(find.textContaining('Data kamu tersimpan di HP ini saja'), findsOneWidget);

    // Anti-signup guards
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Email'), findsNothing);
    expect(find.text('Daftar'), findsNothing);
    expect(find.text('Login'), findsNothing);
  });

  testWidgets('CTA is enabled and tappable', (tester) async {
    await tester.pumpWidget(wrap(const WelcomeScreen()));

    final button = find.widgetWithText(FilledButton, 'Mulai dari HP ini saja');
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).enabled, isTrue);
  });
}

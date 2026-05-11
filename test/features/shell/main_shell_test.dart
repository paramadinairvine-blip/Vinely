import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/app/theme/theme.dart';
import 'package:vinely/features/shell/presentation/main_shell.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget wrap() => ProviderScope(
        child: MaterialApp(
          theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
          home: const MainShell(),
        ),
      );

  testWidgets('renders 3 NavigationDestinations', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('tap Laporan tab switches body to placeholder', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Belum ada laporan'), findsOneWidget);
  });
}

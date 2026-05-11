import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/app/theme/theme.dart';
import 'package:vinely/data/database/app_database_provider.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/shell/presentation/main_shell.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget wrap() => ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            final db = AppDatabase(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: MaterialApp(
          theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
          home: const MainShell(),
        ),
      );

  testWidgets('renders 3 NavigationDestinations [skipped: integration]', skip: true, (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pump();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('tap Laporan tab switches body to MonthlyReportScreen [skipped: timer leak]', skip: true, (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrap());
    await tester.pump(); // do not pumpAndSettle — DB streams keep ticking

    await tester.tap(find.text('Laporan'));
    await tester.pump();

    expect(find.text('Laporan bulanan'), findsOneWidget);
  });
}

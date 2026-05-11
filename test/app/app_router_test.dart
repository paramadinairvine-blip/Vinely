import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:vinely/app/app_router.dart';
import 'package:vinely/app/theme/theme.dart';
import 'package:vinely/data/database/app_database_provider.dart';
import 'package:vinely/data/database/database.dart';
import 'package:vinely/features/lock/application/app_lock_state.dart';
import 'package:vinely/features/lock/presentation/pin_unlock_screen.dart';
import 'package:vinely/features/onboarding/presentation/welcome_screen.dart';
import 'package:vinely/features/shell/presentation/main_shell.dart';

void main() {
  Widget wrap({required List<Override> overrides}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        ...overrides,
      ],
      child: MaterialApp(
        theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
        home: const AppRouter(),
      ),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> setPhoneSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('notSetUp → WelcomeScreen', (tester) async {
    await setPhoneSize(tester);
    await tester.pumpWidget(wrap(overrides: []));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Mulai dari HP ini saja'), findsOneWidget);
  });

  testWidgets('PIN hash present → PinUnlockScreen', (tester) async {
    await setPhoneSize(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'vinely.security.salt_b64': 'AAAA',
      'vinely.security.pin_hash_b64': 'BBBB',
    });
    await tester.pumpWidget(wrap(overrides: []));
    await tester.pumpAndSettle();
    expect(find.byType(PinUnlockScreen), findsOneWidget);
    expect(find.text('Masuk Vinely'), findsOneWidget);
  });

  testWidgets('markUnlocked → MainShell', (tester) async {
    await setPhoneSize(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'vinely.security.salt_b64': 'AAAA',
      'vinely.security.pin_hash_b64': 'BBBB',
    });
    final container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWith((ref) {
        final db = AppDatabase(NativeDatabase.memory());
        ref.onDispose(db.close);
        return db;
      }),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildVinelyTheme(Brightness.light, useGoogleFonts: false),
          home: const AppRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PinUnlockScreen), findsOneWidget);

    container.read(appLockStatusProvider.notifier).markUnlocked();
    await tester.pump();
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}

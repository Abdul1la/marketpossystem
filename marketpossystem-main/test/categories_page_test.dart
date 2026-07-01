import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:market_pos_system/features/auth/state/session_controller.dart';
import 'package:market_pos_system/features/shared/presentation/app_scope.dart';
import 'package:market_pos_system/features/shared/services/permission_service.dart';
import 'package:market_pos_system/features/shared/state/app_controller.dart';
import 'package:market_pos_system/features/shared/state/mock_store.dart';
import 'package:market_pos_system/features/warehouse/presentation/categories_page.dart';
import 'package:market_pos_system/l10n/s.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('creating a category does not crash', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = AppController(
      store: MockStore(),
      session: SessionController(),
      permissionService: const PermissionService(),
    )..isBootstrapping = false;

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => AppScope(
          controller: controller,
          child: const Scaffold(
            body: Padding(padding: EdgeInsets.all(16), child: CategoriesPage()),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Create'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name *'), 'Drinks');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Drinks'), findsWidgets);

    // Open it again, add another, and use "Save & New" too.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Create'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name *'), 'Snacks');
    await tester.pump();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Save & New'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // close it
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Snacks'), findsWidgets);
  });
}

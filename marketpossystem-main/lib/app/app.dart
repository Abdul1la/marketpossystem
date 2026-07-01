import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/auth/state/session_controller.dart';
import '../features/shared/presentation/app_scope.dart';
import '../features/shared/services/permission_service.dart';
import '../features/shared/state/app_controller.dart';
import '../features/shared/state/mock_store.dart';
import '../features/shell/presentation/app_shell.dart';
import '../l10n/s.dart';
import 'theme.dart';

class MarketPosSystemApp extends StatefulWidget {
  const MarketPosSystemApp({super.key, required this.store});

  final MockStore store;

  @override
  State<MarketPosSystemApp> createState() => _MarketPosSystemAppState();
}

class _MarketPosSystemAppState extends State<MarketPosSystemApp> {
  late final AppController controller;

  @override
  void initState() {
    super.initState();
    controller = AppController(
      store: widget.store,
      session: SessionController(),
      permissionService: const PermissionService(),
    );
    controller.bootstrap();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => MaterialApp(
        onGenerateTitle: (context) => S.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: controller.locale,
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        localeResolutionCallback: (locale, supportedLocales) {
          if (locale == null) return const Locale('en');
          for (final supported in supportedLocales) {
            if (supported.languageCode == locale.languageCode) {
              return supported;
            }
          }
          return const Locale('en');
        },
        home: AppScope(controller: controller, child: const AppShell()),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api.dart';
import 'login_page.dart';
import 'manager_page.dart';
import 'scan_page.dart';

/// The manager dashboard is served at /manager; anything else is the scanner.
bool get isManagerMode => Uri.base.path.contains('manager');

void main() {
  runApp(const PriceCheckerApp());
}

class PriceCheckerApp extends StatelessWidget {
  const PriceCheckerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Price Checker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0D7B72),
        useMaterial3: true,
      ),
      // App is right-to-left friendly for Arabic stores.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _Gate(),
    );
  }
}

/// Shows the login page until the employee is signed in, then the scanner.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: api.authChanges,
      builder: (context, snapshot) {
        if (!api.isSignedIn) return const LoginPage();
        return isManagerMode ? const ManagerPage() : const ScanPage();
      },
    );
  }
}

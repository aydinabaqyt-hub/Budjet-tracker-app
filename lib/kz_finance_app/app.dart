import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'theme/app_theme.dart';
import 'ui/screens/auth/auth_gate_screen.dart';
import 'ui/screens/firebase_setup_error_screen.dart';

class KzFinanceReplicaApp extends StatelessWidget {
  const KzFinanceReplicaApp({super.key, this.firebaseInitError});

  final String? firebaseInitError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Qamqor',
      locale: const Locale('kk', 'KZ'),
      supportedLocales: const [Locale('kk', 'KZ')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: const TextScaler.linear(0.80)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: FinanceTheme.dark,
      home: firebaseInitError == null
          ? const AuthGateScreen()
          : FirebaseSetupErrorScreen(errorMessage: firebaseInitError!),
    );
  }
}

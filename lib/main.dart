import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/core/services/theme_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'src/bindings/signals/signals.dart' as rust;
import 'package:flutter/material.dart';
import 'dart:ui';

Future<void> main() async {
  // Control basic windows functions
  WidgetsFlutterBinding.ensureInitialized();

  // Rust rinf
  await initializeRust(assignRustSignal);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onExitRequested: () async {
        finalizeRust(); // Shut down the async Rust runtime.
        return AppExitResponse.exit;
      },
    );

    // Sync native header bar with initial and subsequent settings
    rust.AppSettingsSignal.rustSignalStream.listen((signal) {
      updateNativeHeaderBar(signal.message.mode);
    });
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: rust.AppSettingsSignal.rustSignalStream,
      builder: (context, snapshot) {
        final appSettingsSignal = snapshot.data?.message;
        // TODO: save and read from local storage
        final seedColor = Color(appSettingsSignal?.accentColor ?? 0xFF000000);
        final locale = WidgetsBinding.instance.platformDispatcher.locale;
        final systemLanguage = locale.languageCode;
        String language = appSettingsSignal?.language ?? 'en';
        if (appSettingsSignal?.isSystemLanguage ?? true) {
          language = systemLanguage;
        }

        return MaterialApp.router(
          routerConfig: router,
          title: 'Ruf Control Center',
          themeMode: getThemeMode(appSettingsSignal?.mode),
          theme: getTheme(seedColor),
          darkTheme: getDarkTheme(seedColor),
          supportedLocales: L10n.all,
          locale: Locale(language),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}

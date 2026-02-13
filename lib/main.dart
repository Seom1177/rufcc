import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/features/settings/service/app_preferences.dart';
import 'package:rufcc/features/settings/service/theme_service.dart';
import 'package:rufcc/core/widgets/loading_rufcc.dart';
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

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    _listener.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    final latestSignal = rust.AppSettingsSignal.latestRustSignal;
    if (latestSignal != null &&
        latestSignal.message.mode == rust.ThemeMode.system) {
      updateNativeHeaderBar(rust.ThemeMode.system);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool initPrefs = false; // Flag to initialize preferences only once
    return StreamBuilder(
      stream: rust.AppSettingsSignal.rustSignalStream,
      builder: (context, snapshot) {
        final appSettingsSignal = snapshot.data?.message;

        if (appSettingsSignal == null) {
          return const MaterialApp(home: LoadingRufcc());
        }

        if (!initPrefs) {
          initPreferences();
          initPrefs = true;
        }

        final seedColor = Color(appSettingsSignal.accentColor);
        final locale = WidgetsBinding.instance.platformDispatcher.locale;
        final systemLanguage = locale.languageCode;
        String language = appSettingsSignal.language;
        if (appSettingsSignal.isSystemLanguage) {
          language = systemLanguage;
        }

        return MaterialApp.router(
          routerConfig: router,
          title: 'Ruf Control Center',
          themeMode: getThemeMode(appSettingsSignal.mode),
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

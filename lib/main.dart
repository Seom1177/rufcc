import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Rust runtime
  await initializeRust(rust.assignRustSignal);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppLifecycleListener _listener;
  final _settingsService = AppSettingsService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _listener = AppLifecycleListener(
      onExitRequested: () async {
        finalizeRust();
        return AppExitResponse.exit;
      },
    );

    // Sync native header bar with incoming settings signals
    _settingsService.settingsStream.listen((settings) {
      _settingsService.updateNativeHeaderBar(settings.mode);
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
    // Update native header if it's following system theme
    final current = _settingsService.latestSettings;
    if (current != null && current.mode == rust.ThemeMode.system) {
      _settingsService.updateNativeHeaderBar(rust.ThemeMode.system);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<rust.AppSettingsSignal>(
      stream: _settingsService.settingsStream,
      initialData: _settingsService.latestSettings,
      builder: (context, snapshot) {
        final settings = snapshot.data;

        // If settings haven't arrived yet, trigger init and show loader
        if (settings == null) {
          _settingsService.init();
          return const MaterialApp(
            title: 'Ruf Control Center',
            themeMode: ThemeMode.system,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        final seedColor = Color(settings.accentColor);

        // Resolve locale: use system if preferred, else use stored language
        final String language = settings.isSystemLanguage
            ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
            : settings.language;

        return MaterialApp.router(
          routerConfig: router,
          title: 'Ruf Control Center',
          themeMode: _settingsService.resolveThemeMode(settings.mode),
          theme: _settingsService.getTheme(seedColor),
          darkTheme: _settingsService.getDarkTheme(seedColor),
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

import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/core/services/app_preferences.dart';
import 'package:rufcc/core/services/theme_service.dart';
import 'package:rufcc/core/widgets/loading_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'src/bindings/signals/signals.dart' as rust;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:ui';

/// MethodChannel for window control (show/hide/close)
const _windowChannel = MethodChannel('com.seom88.rufcc/window');

/// Show the main window
Future<void> showWindow() async {
  try {
    await _windowChannel.invokeMethod('showWindow');
  } on PlatformException catch (e) {
    debugPrint('Failed to show window: ${e.message}');
  }
}

/// Hide the main window (minimize to tray)
Future<void> hideWindow() async {
  try {
    await _windowChannel.invokeMethod('hideWindow');
  } on PlatformException catch (e) {
    debugPrint('Failed to hide window: ${e.message}');
  }
}

/// Set whether systray is active (controls window close behavior)
Future<void> setSystrayActive(bool active) async {
  try {
    await _windowChannel.invokeMethod('setSystrayActive', active);
  } on PlatformException catch (e) {
    debugPrint('Failed to set systray active: ${e.message}');
  }
}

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

    // Listen for systray state changes
    rust.SystrayStateSignal.rustSignalStream.listen((signal) {
      final state = signal.message;
      // Update native side about systray state
      setSystrayActive(state.isSupported && state.isEnabled);
    });

    // Listen for systray menu actions
    rust.SystrayMenuActionSignal.rustSignalStream.listen((signal) {
      final action = signal.message.action;
      switch (action) {
        case rust.SystrayAction.showWindow:
          showWindow();
          break;
        case rust.SystrayAction.quit:
          // Finalize Rust and exit
          finalizeRust();
          exit(0);
      }
    });
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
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

import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/core/widgets/loading_rufcc.dart';
import 'src/bindings/bindings.dart' hide ThemeMode;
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
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: rust.AppThemeSignal.rustSignalStream,
      builder: (context, snapshot) {
        final themeSignal = snapshot.data?.message;

        if (themeSignal == null) {
          // themeSignal is the last to be created, so others signals are ready and we can use latestRustSignal freely
          return const Scaffold(body: LoadingRufcc());
        }

        final themeMode = switch (themeSignal.mode) {
          rust.ThemeMode.system => ThemeMode.system,
          rust.ThemeMode.light => ThemeMode.light,
          rust.ThemeMode.dark => ThemeMode.dark,
        };

        final seedColor = Color(themeSignal.accentColor);

        return MaterialApp.router(
          routerConfig: router,
          title: 'Ruf Control Center',
          themeMode: themeMode,
          theme: _getTheme(seedColor),
          darkTheme: _getDarkTheme(seedColor),
        );
      },
    );
  }
}

ThemeData _getTheme(Color seedColor) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
  );
}

ThemeData _getDarkTheme(Color seedColor) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
      surface: Colors.black,
    ),
    scaffoldBackgroundColor: Colors.black,
    // canvasColor: Colors.black,
  );
}

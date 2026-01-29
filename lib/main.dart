import 'package:rinf/rinf.dart';
import 'package:rufcc/core/routing/app_router.dart';
import 'package:rufcc/core/services/theme_service.dart';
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
        final seedColor = Color(themeSignal?.accentColor ?? 0xFF000000);

        return MaterialApp.router(
          routerConfig: router,
          title: 'Ruf Control Center',
          themeMode: getThemeMode(themeSignal?.mode),
          theme: getTheme(seedColor),
          darkTheme: getDarkTheme(seedColor),
        );
      },
    );
  }
}

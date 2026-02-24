import 'package:rinf/rinf.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:rufcc/core/routing/cubit/navigation_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/systray_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Rust runtime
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
  late final SettingsCubit _settingsCubit;
  late final SystrayCubit _systrayCubit;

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

    _settingsCubit = SettingsCubit();
    _navigationCubit = NavigationCubit(settingsCubit: _settingsCubit);
    _systrayCubit = SystrayCubit(settingsCubit: _settingsCubit);
  }

  late final NavigationCubit _navigationCubit;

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
    if (_settingsCubit.state.themeMode == ThemeMode.system) {
      _settingsCubit.updateNativeHeaderBar(ThemeMode.system);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _navigationCubit),
        BlocProvider.value(value: _systrayCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final String language = state.language == null
              ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
              : state.language!;

          return MaterialApp.router(
            routerConfig: _navigationCubit.router,
            title: 'Ruf Control Center',
            themeMode: state.themeMode,
            theme: state.theme,
            darkTheme: state.darkTheme,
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
      ),
    );
  }
}

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rufcc/core/routing/cubit/navigation_cubit.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/l10n/cubit/language_cubit.dart';
import 'package:rufcc/core/l10n/l10n.dart';
import 'package:rufcc/core/services/window_header_service.dart';
import 'package:rufcc/core/theme/cubit/theme_cubit.dart';
import 'package:rufcc/features/system/cubit/system_cubit.dart';
import 'package:rufcc/features/systray/cubit/systray_cubit.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rinf/rinf.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Rust runtime
  await initializeRust(assignRustSignal);

  // Initialize HydratedBloc
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationSupportDirectory()).path,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppLifecycleListener _listener;
  late final WindowHeaderService _windowHeaderService;
  late final ThemeCubit _themeCubit;
  late final LanguageCubit _languageCubit;
  late final SystrayCubit _systrayCubit;
  late final NavigationCubit _navigationCubit;
  late final SystemCubit _systemCubit;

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

    _windowHeaderService = WindowHeaderService();
    _themeCubit = ThemeCubit();
    _navigationCubit = NavigationCubit();
    _systrayCubit = SystrayCubit(windowHeaderService: _windowHeaderService);
    _languageCubit = LanguageCubit();
    _languageCubit.loadSettings(
      systemLanguage:
          WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    _systemCubit = SystemCubit();
  }

  void _updateNativeHeader(ThemeMode mode) {
    bool isDark;
    if (mode == ThemeMode.system) {
      isDark =
          SchedulerBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } else {
      isDark = mode == ThemeMode.dark;
    }
    _windowHeaderService.setNativeHeaderDark(isDark);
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
    if (_themeCubit.state.themeMode == ThemeMode.system) {
      _updateNativeHeader(ThemeMode.system);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _themeCubit),
        BlocProvider.value(value: _navigationCubit),
        BlocProvider.value(value: _systrayCubit),
        BlocProvider.value(value: _languageCubit),
        BlocProvider.value(value: _systemCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ThemeCubit, ThemeState>(
            listener: (context, state) {
              _updateNativeHeader(state.themeMode);
            },
          ),
          BlocListener<LanguageCubit, LanguageState>(
            listener: (context, state) {
              _systrayCubit.updateLanguage(state.language);
            },
          ),
        ],
        child: Builder(
          builder: (context) {
            final themeMode = context.select(
              (ThemeCubit cubit) => cubit.state.themeMode,
            );
            final lightTheme = context.select(
              (ThemeCubit cubit) => cubit.state.lightTheme,
            );
            final darkTheme = context.select(
              (ThemeCubit cubit) => cubit.state.darkTheme,
            );
            final language = context.select(
              (LanguageCubit cubit) => cubit.state.language,
            );

            return MaterialApp.router(
              routerConfig: _navigationCubit.state.router,
              title: 'Ruf Control Center',
              themeMode: themeMode,
              theme: lightTheme,
              darkTheme: darkTheme,
              locale: Locale(language),
              supportedLocales: L10n.all,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            );
          },
        ),
      ),
    );
  }
}

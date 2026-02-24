import 'dart:async';
import 'package:rinf/rinf.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/l10n/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/core/settings/cubit/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/scheduler.dart';
import 'package:rufcc/core/routing/cubit/navigation_cubit.dart';
import 'package:rufcc/features/systray/cubit/systray_cubit.dart';

import 'package:rufcc/core/settings/cubit/settings_state.dart';
import 'package:rufcc/core/services/window_header_service.dart';
import 'package:rufcc/core/settings/mappers/app_theme_mapper.dart';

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
  late final WindowHeaderService _windowHeaderService;
  late final SettingsCubit _settingsCubit;
  late final SystrayCubit _systrayCubit;
  late final NavigationCubit _navigationCubit;
  late final StreamSubscription _settingsSubscription;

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
    _settingsCubit = SettingsCubit();
    _navigationCubit = NavigationCubit();
    _systrayCubit = SystrayCubit(windowHeaderService: _windowHeaderService);

    _settingsSubscription = _settingsCubit.stream.listen((state) {
      _updateCubitsLanguage(state.language);
      _updateNativeHeader(state.themeMode);
    });
  }

  void _updateCubitsLanguage(String? language) {
    if (language == null) {
      final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
      _navigationCubit.updateLanguage(systemLocale.languageCode);
      _systrayCubit.updateLanguage(systemLocale.languageCode);
    } else {
      _navigationCubit.updateLanguage(language);
      _systrayCubit.updateLanguage(language);
    }
  }

  void _updateNativeHeader(AppThemeMode mode) {
    bool isDark;
    if (mode == AppThemeMode.system) {
      isDark =
          SchedulerBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } else {
      isDark = mode == AppThemeMode.dark;
    }
    _windowHeaderService.setNativeHeaderDark(isDark);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _listener.dispose();
    _settingsSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    // Update native header if it's following system theme
    if (_settingsCubit.state.themeMode == AppThemeMode.system) {
      _updateNativeHeader(AppThemeMode.system);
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
      child: Builder(
        builder: (context) {
          final state = context.watch<SettingsCubit>().state;
          final String language = state.language == null
              ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
              : state.language!;

          return MaterialApp.router(
            routerConfig: _navigationCubit.state.router,
            title: 'Ruf Control Center',
            themeMode: AppThemeMapper.toThemeMode(state.themeMode),
            theme: AppThemeMapper.toLight(state.accentColor),
            darkTheme: AppThemeMapper.toDark(state.accentColor),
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

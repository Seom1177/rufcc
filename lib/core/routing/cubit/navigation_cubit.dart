import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/layout/main_layout.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'dart:ui' as ui;

/// [NavigationCubit] manages the application's routing state.
///
/// It acts as the "source of truth" for available routes, dynamically
/// adjusting them based on hardware signals received from the Rust backend.
/// It also encapsulates the [GoRouter] instance and keeps the selected index
/// synchronized with the current URL.
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit({required this.settingsCubit})
    : super(NavigationState.initial()) {
    router = _createRouter();
    _init();
  }

  /// The application's router instance.
  late final GoRouter router;

  /// Reference to [SettingsCubit] used to track language changes.
  final SettingsCubit settingsCubit;

  StreamSubscription? _asusStatusSubscription;
  StreamSubscription? _systemInfoSubscription;
  StreamSubscription? _settingsSubscription;

  AppLocalizations? _l10n;

  /// Creates the [GoRouter] configuration.
  ///
  /// It registers all possible routes to ensure deep links and navigation
  /// work correctly even if a feature is not yet visible in the UI.
  GoRouter _createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return MainLayout(child: child);
          },
          // We register every possible route so GoRouter can handle them
          routes: AppRoutes.allPossible
              .map(
                (route) => GoRoute(
                  path: route.path,
                  builder: (context, state) => route.screen,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  /// Initializes hardware signal listeners and route updates.
  void _init() {
    // Perform initial route calculation
    _updateRoutes();

    // Load initial translations and listen to language changes
    _updateTranslations(settingsCubit.state.language);
    _settingsSubscription = settingsCubit.stream.listen((settings) {
      _updateTranslations(settings.language);
    });

    // Listen to real-time hardware status changes (e.g., asusd enabled/disabled)
    _asusStatusSubscription = rust.AsusStatusSignal.rustSignalStream.listen((
      signal,
    ) {
      _updateRoutes(asusStatus: signal.message);
    });

    // Listen to system info updates (e.g., vendor/model detection)
    _systemInfoSubscription = rust.SystemInfoSignal.rustSignalStream.listen((
      signal,
    ) {
      _updateRoutes(systemInfo: signal.message);
    });

    // Synchronize selected index when the URL changes externally (buttons, physical back, etc.)
    router.routerDelegate.addListener(_onRouterChanged);
  }

  /// Synchronizes the [selectedIndex] state with the current [GoRouter] location.
  void _onRouterChanged() {
    final location = router.routerDelegate.currentConfiguration.uri.path;
    final index = state.currentRoutes.indexWhere(
      (route) => route.path == location,
    );
    if (index != -1 && index != state.selectedIndex) {
      emit(state.copyWith(selectedIndex: index));
      _updateTitle();
    }
  }

  /// Recalculates available routes based on current hardware support.
  ///
  /// If [asusStatus] or [systemInfo] are provided, they are used;
  /// otherwise, it falls back to the latest cached signals.
  void _updateRoutes({
    rust.AsusStatusSignal? asusStatus,
    rust.SystemInfoSignal? systemInfo,
  }) {
    // Get latest data from parameters or singleton cache
    final status =
        asusStatus ?? rust.AsusStatusSignal.latestRustSignal?.message;
    final info = systemInfo ?? rust.SystemInfoSignal.latestRustSignal?.message;

    // 1. Core base routes (Home, GPU, etc.)
    final List<MyRoutes> baseRoutes = AppRoutes.base;

    // 2. Hardware specific routes (OEM)
    List<MyRoutes>? oemRoutes;
    if (info != null && info.vendor.oem == rust.OEM.asus) {
      oemRoutes = _calculateAsusRoutes(status);
    }

    // 3. Application utility routes (Settings, About)
    final List<MyRoutes> finalRoutes = AppRoutes.appRelated;

    // Merge everything for the current visible menu
    final currentRoutes = [
      ...baseRoutes,
      if (oemRoutes != null) ...oemRoutes,
      ...finalRoutes,
    ];

    emit(
      state.copyWith(
        currentRoutes: currentRoutes,
        baseRoutes: baseRoutes,
        oemRoutes: oemRoutes,
        finalRoutes: finalRoutes,
      ),
    );

    // Ensure selected index is accurate with the new route list
    _onRouterChanged();
  }

  /// Maps Asus d-bus interfaces to their respective UI routes.
  List<MyRoutes> _calculateAsusRoutes(rust.AsusStatusSignal? status) {
    if (status == null || !status.isAsusdEnabled) return [];

    final List<MyRoutes> supported = [];
    final interfaces = status.interfaces;

    if (interfaces.contains(rust.AsusdInterfacesNames.aura)) {
      supported.add(AppRoutes.auraSync);
    }
    if (interfaces.contains(rust.AsusdInterfacesNames.fanCurves)) {
      supported.add(AppRoutes.fanCurves);
    }
    if (interfaces.contains(rust.AsusdInterfacesNames.platform)) {
      supported.add(AppRoutes.power);
    }
    if (interfaces.contains(rust.AsusdInterfacesNames.asusArmoury)) {
      supported.add(AppRoutes.armoury);
    }
    if (interfaces.contains(rust.AsusdInterfacesNames.animeMatrix)) {
      supported.add(AppRoutes.animeMatrix);
    }

    return supported;
  }

  /// Navigates to a specific route by its index in the current route list.
  void navigateTo(int index) {
    if (index >= 0 && index < state.currentRoutes.length) {
      router.go(state.currentRoutes[index].path);
    }
  }

  /// Resolves the current locale and loads the matching [AppLocalizations].
  void _updateTranslations(String? languageCode) {
    final locale = languageCode != null
        ? Locale(languageCode)
        : ui.PlatformDispatcher.instance.locale;

    _l10n = lookupAppLocalizations(locale);
    _updateTitle();
  }

  /// Updates the localized title in the state based on the current selection.
  void _updateTitle() {
    final l10n = _l10n;
    if (l10n == null) return;

    final currentRoute = state.currentRoutes[state.selectedIndex];
    final title = getIntlNameRoute(currentRoute, l10n);

    emit(state.copyWith(title: title));
  }

  @override
  Future<void> close() {
    _asusStatusSubscription?.cancel();
    _systemInfoSubscription?.cancel();
    _settingsSubscription?.cancel();
    router.routerDelegate.removeListener(_onRouterChanged);
    return super.close();
  }
}

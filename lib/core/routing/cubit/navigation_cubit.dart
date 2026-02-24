import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/layout/main_layout.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

/// [NavigationCubit] manages the application's routing state.
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(NavigationState.initial(_createRouter())) {
    _init();
  }

  StreamSubscription? _asusStatusSubscription;
  StreamSubscription? _systemInfoSubscription;

  AppLocalizations? _l10n;

  static GoRouter _createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return MainLayout(child: child);
          },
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

  void _init() {
    _updateRoutes();

    _asusStatusSubscription = rust.AsusStatusSignal.rustSignalStream.listen((
      signal,
    ) {
      _updateRoutes(asusStatus: signal.message);
    });

    _systemInfoSubscription = rust.SystemInfoSignal.rustSignalStream.listen((
      signal,
    ) {
      _updateRoutes(systemInfo: signal.message);
    });

    state.router.routerDelegate.addListener(_onRouterChanged);
  }

  void _onRouterChanged() {
    final location = state.router.routerDelegate.currentConfiguration.uri.path;
    final index = state.currentRoutes.indexWhere(
      (route) => route.path == location,
    );
    if (index != -1 && index != state.selectedIndex) {
      emit(state.copyWith(selectedIndex: index));
      _updateTitle();
    }
  }

  void _updateRoutes({
    rust.AsusStatusSignal? asusStatus,
    rust.SystemInfoSignal? systemInfo,
  }) {
    final status =
        asusStatus ?? rust.AsusStatusSignal.latestRustSignal?.message;
    final info = systemInfo ?? rust.SystemInfoSignal.latestRustSignal?.message;

    final List<MyRoutes> baseRoutes = AppRoutes.base;

    List<MyRoutes>? oemRoutes;
    if (info != null && info.vendor.oem == rust.OEM.asus) {
      oemRoutes = _calculateAsusRoutes(status);
    }

    final List<MyRoutes> finalRoutes = AppRoutes.appRelated;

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

    _onRouterChanged();
  }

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

  void navigateTo(int index) {
    if (index >= 0 && index < state.currentRoutes.length) {
      state.router.go(state.currentRoutes[index].path);
    }
  }

  void updateLanguage(String? languageCode) {
    final locale = languageCode != null
        ? ui.Locale(languageCode)
        : ui.PlatformDispatcher.instance.locale;

    _l10n = lookupAppLocalizations(locale);
    _updateTitle();
  }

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
    state.router.routerDelegate.removeListener(_onRouterChanged);
    return super.close();
  }
}

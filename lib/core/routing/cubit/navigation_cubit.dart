import 'dart:async';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

/// [NavigationCubit] manages the application's routing state.
class NavigationCubit extends HydratedCubit<NavigationState> {
  NavigationCubit() : super(NavigationState.initial(AppRoutes.createRouter())) {
    final restoredIndex = state.selectedIndex;
    _init();

    // Restore navigation if a previous index was recovered
    if (restoredIndex != 0) {
      navigateTo(restoredIndex);
    }
  }

  StreamSubscription? _asusStatusSubscription;
  StreamSubscription? _systemInfoSubscription;

  void _init() {
    _updateRoutes();

    _systemInfoSubscription = rust.SystemInfoSignal.rustSignalStream.listen((
      signal,
    ) {
      _updateRoutes(
        systemInfo: signal.message,
        asusStatus: signal.message.backendStatus.asusStatus,
      );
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
    }
  }

  void _updateRoutes({
    rust.AsusStatus? asusStatus,
    rust.SystemInfoSignal? systemInfo,
  }) {
    final info = systemInfo ?? rust.SystemInfoSignal.latestRustSignal?.message;

    final bool isAsus = info?.vendor.oem == rust.OEM.asus;
    final oemRoutes = _calculateAsusRoutes(asusStatus, isAsus);
    final baseRoutes = AppRoutes.base.map((route) {
      if (route.path == '/gpu-settings') {
        final isEnabled = info?.backendStatus.isCardwiredEnabled == true ||
            info?.backendStatus.asusStatus.isAsusdEnabled == true;
        if (route.isEnabled == isEnabled) return route;
        return route.copyWith(isEnabled: isEnabled);
      }
      return route;
    }).toList();

    final finalRoutes = AppRoutes.appRelated;
    final currentRoutes = [
      ...baseRoutes,
      ...oemRoutes,
      ...finalRoutes,
    ];

    emit(
      state.copyWith(
        currentRoutes: currentRoutes,
        oemRoutes: oemRoutes,
        baseRoutes: baseRoutes,
        finalRoutes: finalRoutes,
      ),
    );

    _onRouterChanged();
  }

  List<MyRoutes> _calculateAsusRoutes(rust.AsusStatus? status, bool isAsus) {
    if (!isAsus || status == null || !status.isAsusdEnabled) {
      return AppRoutes.asusRelated
          .map((route) => route.copyWith(isEnabled: false))
          .toList();
    }

    final interfaces = status.interfaces;

    return [
      AppRoutes.auraSync.copyWith(
        isEnabled: interfaces.contains(rust.AsusdInterfacesNames.aura),
      ),
      AppRoutes.fanCurves.copyWith(
        isEnabled: interfaces.contains(rust.AsusdInterfacesNames.fanCurves),
      ),
      AppRoutes.power.copyWith(
        isEnabled: interfaces.contains(rust.AsusdInterfacesNames.platform),
      ),
      AppRoutes.armoury.copyWith(
        isEnabled: interfaces.contains(rust.AsusdInterfacesNames.asusArmoury),
      ),
      AppRoutes.animeMatrix.copyWith(
        isEnabled: interfaces.contains(rust.AsusdInterfacesNames.animeMatrix),
      ),
    ];
  }

  void navigateTo(int index) {
    if (index >= 0 && index < state.currentRoutes.length) {
      final route = state.currentRoutes[index];
      if (route.isEnabled) {
        state.router.go(route.path);
      }
    }
  }

  @override
  NavigationState? fromJson(Map<String, dynamic> json) {
    final index = json['nav_selectedIndex'] as int? ?? 0;
    return NavigationState.initial(
      AppRoutes.createRouter(),
    ).copyWith(selectedIndex: index);
  }

  @override
  Map<String, dynamic>? toJson(NavigationState state) {
    return {'nav_selectedIndex': state.selectedIndex};
  }

  @override
  Future<void> close() {
    _asusStatusSubscription?.cancel();
    _systemInfoSubscription?.cancel();
    state.router.routerDelegate.removeListener(_onRouterChanged);
    return super.close();
  }
}

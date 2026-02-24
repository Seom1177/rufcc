import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/layout/main_layout.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(NavigationState.initial()) {
    router = _createRouter();
    _init();
  }
  late final GoRouter router;
  StreamSubscription? _asusStatusSubscription;
  StreamSubscription? _systemInfoSubscription;

  GoRouter _createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return MainLayout(child: child);
          },
          routes: getFullPossibleRoutes()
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
      _,
    ) {
      _updateRoutes();
    });

    _systemInfoSubscription = rust.SystemInfoSignal.rustSignalStream.listen((
      _,
    ) {
      _updateRoutes();
    });

    // Listen to router changes to update selectedIndex
    router.routerDelegate.addListener(_onRouterChanged);
  }

  void _onRouterChanged() {
    final location = router.routerDelegate.currentConfiguration.uri.path;
    final index = state.currentRoutes.indexWhere(
      (route) => route.path == location,
    );
    if (index != -1 && index != state.selectedIndex) {
      emit(state.copyWith(selectedIndex: index));
    }
  }

  void _updateRoutes() {
    final currentRoutes = getAllRoutes();
    final oemRoutes = getOEMRoutes();
    final baseRoutes = getInitialRoutes();
    final finalRoutes = getFinalRoutes();

    emit(
      state.copyWith(
        currentRoutes: currentRoutes,
        baseRoutes: baseRoutes,
        oemRoutes: oemRoutes,
        finalRoutes: finalRoutes,
      ),
    );

    // Also ensure selectedIndex is correct for the new routes list
    _onRouterChanged();
  }

  void updateSelectedIndex(int index) {
    if (state.selectedIndex != index) {
      emit(state.copyWith(selectedIndex: index));
    }
  }

  void navigateTo(int index) {
    if (index >= 0 && index < state.currentRoutes.length) {
      router.go(state.currentRoutes[index].path);
    }
  }

  @override
  Future<void> close() {
    _asusStatusSubscription?.cancel();
    _systemInfoSubscription?.cancel();
    router.routerDelegate.removeListener(_onRouterChanged);
    return super.close();
  }
}

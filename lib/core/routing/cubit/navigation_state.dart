import 'package:equatable/equatable.dart';
import 'package:rufcc/core/routing/routes_helper.dart';

/// Represents the current state of navigation within the application.
class NavigationState extends Equatable {
  /// Defines the initial state with base and app-related routes.
  factory NavigationState.initial() {
    return NavigationState(
      currentRoutes: AppRoutes.base + AppRoutes.appRelated,
      baseRoutes: AppRoutes.base,
      oemRoutes: null,
      finalRoutes: AppRoutes.appRelated,
      selectedIndex: 0,
      title: '',
    );
  }

  const NavigationState({
    required this.currentRoutes,
    required this.baseRoutes,
    this.oemRoutes,
    required this.finalRoutes,
    required this.selectedIndex,
    required this.title,
  });

  /// The list of all currently visible/accessible routes in the UI.
  final List<MyRoutes> currentRoutes;

  /// Fundamental application routes (e.g., Home, GPU).
  final List<MyRoutes> baseRoutes;

  /// Hardware-specific routes discovered at runtime (e.g., Asus Aura, Fan Curves).
  final List<MyRoutes>? oemRoutes;

  /// Secondary application routes (e.g., Settings, About).
  final List<MyRoutes> finalRoutes;

  /// The index of the currently active route within the [currentRoutes] list.
  final int selectedIndex;

  /// The localized title of the current route.
  final String title;

  /// Creates a copy of this state with the given fields replaced by the new values.
  NavigationState copyWith({
    List<MyRoutes>? currentRoutes,
    List<MyRoutes>? baseRoutes,
    List<MyRoutes>? oemRoutes,
    List<MyRoutes>? finalRoutes,
    int? selectedIndex,
    String? title,
  }) {
    return NavigationState(
      currentRoutes: currentRoutes ?? this.currentRoutes,
      baseRoutes: baseRoutes ?? this.baseRoutes,
      oemRoutes: oemRoutes ?? this.oemRoutes,
      finalRoutes: finalRoutes ?? this.finalRoutes,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      title: title ?? this.title,
    );
  }

  @override
  List<Object?> get props => [
    currentRoutes,
    baseRoutes,
    oemRoutes,
    finalRoutes,
    selectedIndex,
    title,
  ];
}

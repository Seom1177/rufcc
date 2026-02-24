import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:equatable/equatable.dart';

class NavigationState extends Equatable {
  factory NavigationState.initial() {
    return NavigationState(
      currentRoutes: getAllRoutes(),
      baseRoutes: getInitialRoutes(),
      oemRoutes: getOEMRoutes(),
      finalRoutes: getFinalRoutes(),
      selectedIndex: 0,
    );
  }

  const NavigationState({
    required this.currentRoutes,
    required this.baseRoutes,
    this.oemRoutes,
    required this.finalRoutes,
    required this.selectedIndex,
  });
  final List<MyRoutes> currentRoutes;
  final List<MyRoutes> baseRoutes;
  final List<MyRoutes>? oemRoutes;
  final List<MyRoutes> finalRoutes;
  final int selectedIndex;

  NavigationState copyWith({
    List<MyRoutes>? currentRoutes,
    List<MyRoutes>? baseRoutes,
    List<MyRoutes>? oemRoutes,
    List<MyRoutes>? finalRoutes,
    int? selectedIndex,
  }) {
    return NavigationState(
      currentRoutes: currentRoutes ?? this.currentRoutes,
      baseRoutes: baseRoutes ?? this.baseRoutes,
      oemRoutes: oemRoutes ?? this.oemRoutes,
      finalRoutes: finalRoutes ?? this.finalRoutes,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  List<Object?> get props => [
    currentRoutes,
    baseRoutes,
    oemRoutes,
    finalRoutes,
    selectedIndex,
  ];
}

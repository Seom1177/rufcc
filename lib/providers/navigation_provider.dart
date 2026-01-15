import 'package:riverpod_annotation/riverpod_annotation.dart';

// IMPORTANTE: Este archivo generará navigation_provider.g.dart
part 'navigation_provider.g.dart';

// Provider para el estado de expansión del NavigationRail
@riverpod
class NavRailExpanded extends _$NavRailExpanded {
  @override
  bool build() {
    return true;
  }

  void toggle() {
    state = !state;
  }

  void expand() {
    state = true;
  }

  void collapse() {
    state = false;
  }
}
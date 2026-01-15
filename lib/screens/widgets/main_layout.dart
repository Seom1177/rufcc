import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/config/constants/my_routes.dart';
import 'package:rufcc/providers/navigation_provider.dart';

class MainLayout extends ConsumerWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < myRoutes.length; i++) {
      if (location == myRoutes[i].path) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = ref.watch(navRailExpandedProvider);
    final selectedIndex = _calculateSelectedIndex(context);
    final colorScheme = Theme.of(context).colorScheme;

    // TODO: Create my own NavigationRail widget to improve desktop look
    return Scaffold(
      body: Row(
        mainAxisAlignment: .start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NavigationRail(
                backgroundColor: colorScheme.surfaceContainer,
                extended: isExpanded,
                selectedIndex: selectedIndex,
                onDestinationSelected: (int index) {
                  context.go(myRoutes[index].path);
                },
                labelType: isExpanded
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.selected,
                selectedLabelTextStyle: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelTextStyle: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                ),
                leading: Text(
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                  'Ruf Control Center',
                ),
                destinations: myRoutes
                    .map(
                      (route) => NavigationRailDestination(
                        icon: route.icon,
                        label: Text(route.name),
                      ),
                    )
                    .toList(),
                scrollable: true,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

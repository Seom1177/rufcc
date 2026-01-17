import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/config/constants/my_routes.dart';
import 'package:rufcc/config/constants/my_themes.dart';
import 'package:window_manager/window_manager.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: .center,
        children: [
          const _NavRail(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRail extends StatelessWidget {
  const _NavRail();
  // TODO: Create my own NavigationRail widget to improve desktop look
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < myRoutes.length; i++) {
      if (location == myRoutes[i].path) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final colorScheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final expanded = width >= 700;

    final exitW = expanded
        ? [const Icon(LucideIcons.logOut), const Text('Exit')]
        : [const Icon(LucideIcons.logOut)];

    final destinations = myRoutes
        .map(
          (route) => NavigationRailDestination(
            icon: route.icon,
            label: Text(route.name),
          ),
        )
        .toList();

    return Padding(
      padding: const .only(bottom: 10, top: 10, left: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCirc,
        width: expanded ? 200 : 75,
        child: ClipRRect(
          borderRadius: globaBorderRadiuscircular,
          child: NavigationRail(
            backgroundColor: colorScheme.surfaceContainerLow,
            extended: expanded,
            selectedIndex: selectedIndex,
            onDestinationSelected: (int index) {
              context.go(myRoutes[index].path);
            },
            selectedLabelTextStyle: TextStyle(
              color: colorScheme.primary,
              fontWeight: .bold,
            ),
            unselectedLabelTextStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
            leading: SelectableText(
              style: TextStyle(color: colorScheme.primary, fontWeight: .bold),
              expanded ? 'Ruf Control Center' : 'Ruf',
            ),
            destinations: destinations,
            scrollable: true,
            trailingAtBottom: true,
            trailing: SizedBox(
              width: 250,
              height: 40,
              child: TextButton(
                onPressed: () async => await windowManager.close(),
                child: Wrap(
                  spacing: 20,
                  children: exitW,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

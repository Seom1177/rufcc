import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/config/my_themes.dart';
import 'package:rufcc/core/routing/routes_helper.dart';

// TODO: Refactor this when custom navigation rail are ready
// Use getFullPossibleRoutes for the router, but we'll use a dynamic list for the UI
final allPossibleRoutes = getFullPossibleRoutes();

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, required this.child});
  final Widget child;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final currentRoutes = getAllRoutes();

    // Validate routes list is not empty
    if (currentRoutes.isEmpty) {
      return const Scaffold(body: Center(child: Text('No routes available')));
    }

    final index = _calculateSelectedIndex(context, currentRoutes);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        titleTextStyle: textTheme.headlineMedium,
        backgroundColor: colorScheme.surfaceContainer,
        title: Text(currentRoutes[index].name),
        leading: IconButton(
          icon: const Icon(LucideIcons.menu),
          onPressed: () {
            setState(() {
              isExpanded = !isExpanded;
            });
          },
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _NavRail(expanded: isExpanded, routes: currentRoutes),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: widget.child,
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
  const _NavRail({required this.expanded, required this.routes});
  final bool expanded;
  final List<MyRoutes> routes;
  // TODO: Create my own NavigationRail widget to improve desktop look

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context, routes);
    final colorScheme = Theme.of(context).colorScheme;

    final exitW = expanded
        ? [const Icon(LucideIcons.logOut), const Text('Exit')]
        : [const Icon(LucideIcons.logOut)];

    final destinations = routes
        .map(
          (route) => NavigationRailDestination(
            icon: route.icon,
            label: expanded ? Text(route.name) : Container(),
          ),
        )
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 10, left: 10),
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
              context.go(routes[index].path);
            },
            selectedLabelTextStyle: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold, // Fixed: was .bold
            ),
            unselectedLabelTextStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
            destinations: destinations,
            scrollable: true,
            trailingAtBottom: true,
            trailing: SizedBox(
              width: 250,
              height: 40,
              child: TextButton(
                onPressed: () => exit(0),
                child: Wrap(spacing: 20, children: exitW),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

int _calculateSelectedIndex(BuildContext context, List<MyRoutes> routes) {
  if (routes.isEmpty) return 0;

  final String location = GoRouterState.of(context).uri.path;
  for (int i = 0; i < routes.length; i++) {
    if (location == routes[i].path) return i;
  }
  return 0;
}

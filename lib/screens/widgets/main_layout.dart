import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/config/constants/my_routes.dart';
import 'package:rufcc/config/constants/my_themes.dart';

class MainLayout extends StatefulWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        titleTextStyle: textTheme.headlineMedium,
        backgroundColor: colorScheme.surfaceContainer,
        title: Text(myRoutes[_calculateSelectedIndex(context)].name),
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
        crossAxisAlignment: .center,
        children: [
          _NavRail(expanded: isExpanded),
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
                      child: widget.child,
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
  const _NavRail({required this.expanded});
  final expanded;
  // TODO: Create my own NavigationRail widget to improve desktop look

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final colorScheme = Theme.of(context).colorScheme;

    final exitW = expanded
        ? [const Icon(LucideIcons.logOut), const Text('Exit')]
        : [const Icon(LucideIcons.logOut)];

    final destinations = myRoutes
        .map(
          (route) => NavigationRailDestination(
            icon: route.icon,
            label: expanded ? Text(route.name) : Container(),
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

int _calculateSelectedIndex(BuildContext context) {
  final String location = GoRouterState.of(context).uri.path;
  for (int i = 0; i < myRoutes.length; i++) {
    if (location == myRoutes[i].path) return i;
  }
  return 0;
}

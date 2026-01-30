import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/widgets/loading_rufcc.dart';
import 'package:rufcc/core/widgets/navigation_rail_rufcc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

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
    return StreamBuilder(
      stream: rust.SystemInfoSignal.rustSignalStream,
      builder: (context, asyncSnapshot) {
        final systemInfoSignal = asyncSnapshot.data?.message;

        if (systemInfoSignal == null) {
          // systemInfoSignal is the last to be created, so others signals are ready and we can use latestRustSignal freely
          return const Scaffold(body: LoadingRufcc());
        }

        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final currentRoutes = getAllRoutes();
        final index = _calculateSelectedIndex(context, currentRoutes);

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            titleTextStyle: textTheme.headlineMedium,
            backgroundColor: colorScheme.surfaceContainer,
            title: Text(getIntlNameRoute(currentRoutes[index], context)),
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
              NavigationRailRufcc(
                expanded: isExpanded,
                routes: currentRoutes,
                selectedIndex: index,
                onDestinationSelected: (int selectedIndex) {
                  context.go(currentRoutes[selectedIndex].path);
                },
                onExit: () => exit(0),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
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
      },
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

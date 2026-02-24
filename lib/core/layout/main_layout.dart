import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/navigation_rail_rufcc.dart';

import 'package:rufcc/core/routing/cubit/navigation_cubit.dart';
import 'package:rufcc/core/routing/cubit/navigation_state.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sizeApp = MediaQuery.of(context).size;
    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, navState) {
        final currentRoutes = navState.currentRoutes;
        final index = navState.selectedIndex;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            titleTextStyle: textTheme.headlineMedium,
            backgroundColor: colorScheme.surfaceContainer,
            title: Text(navState.title),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              NavigationRailRufcc(
                expanded: sizeApp.width > 900,
                routes: currentRoutes,
                baseRoutes: navState.baseRoutes,
                oemRoutes: navState.oemRoutes,
                finalRoutes: navState.finalRoutes,
                selectedIndex: index,
                onDestinationSelected: (int selectedIndex) {
                  context.read<NavigationCubit>().navigateTo(selectedIndex);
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
                        child: child,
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

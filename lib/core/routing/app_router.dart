import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/routing/routes_helper.dart';
import 'package:rufcc/core/widgets/main_layout.dart';

final _shellNavigatorKey = GlobalKey<NavigatorState>();

final myRoutes = getFullPossibleRoutes();

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        // MainLayout se mantiene mientras navegas
        return MainLayout(child: child);
      },
      routes: myRoutes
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

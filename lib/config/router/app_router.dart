import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/config/constants/my_routes.dart';
import 'package:rufcc/screens/widgets/main_layout.dart';

final _shellNavigatorKey = GlobalKey<NavigatorState>();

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

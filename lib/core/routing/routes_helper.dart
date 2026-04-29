import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/routing/models/route_model.dart';
export 'package:rufcc/core/routing/models/route_model.dart';
import 'package:rufcc/features/about/view/about_screen.dart';
import 'package:rufcc/features/gpu/view/gpu_screen.dart';
import 'package:rufcc/features/home/view/home_screen.dart';
import 'package:rufcc/features/power/view/power_screen.dart';
import 'package:rufcc/features/settings/view/settings_screen.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:rufcc/core/layout/main_layout.dart';
import '../../vendor/asus/features/anime_matrix/view/anime_matrix_screen.dart';
import '../../vendor/asus/features/armoury/view/armoury_screen.dart';
import '../../vendor/asus/features/aura/view/aura_screen.dart';
import '../../vendor/asus/features/fan/view/fan_screen.dart';

/// Static configuration for all application routes.
///
/// This class holds the definition of each page but does not contain
/// the logic for visibility or navigation.
class AppRoutes {
  // --- General Routes ---
  static final home = MyRoutes(
    name: 'Home',
    path: '/',
    screen: const HomeScreen(),
    icon: const Icon(LucideIcons.house),
  );

  static final gpu = MyRoutes(
    name: 'Gpu settings',
    path: '/gpu-settings',
    screen: const GpuScreen(),
    icon: const Icon(LucideIcons.gpu),
    isEnabled: false,
  );

  /// Fundamental routes available regardless of hardware.
  static final List<MyRoutes> base = [home, gpu];

  // --- Asus Specific Routes ---
  static final auraSync = MyRoutes(
    name: 'Arura sync',
    path: '/asus-arura-sync',
    screen: const AuraScreen(),
    icon: const Icon(LucideIcons.keyboard),
  );

  static final fanCurves = MyRoutes(
    name: 'Fan curves',
    path: '/asus-fan-curves',
    screen: const AsusFanScreen(),
    icon: const Icon(LucideIcons.fan),
  );

  static final power = MyRoutes(
    name: 'Power',
    path: '/asus-power',
    screen: const PowerSettingsScreen(),
    icon: const Icon(LucideIcons.batteryCharging),
  );

  static final animeMatrix = MyRoutes(
    name: 'AniMe matrix',
    path: '/asus-anime-matrix',
    screen: const AnimeMatrixScreen(),
    icon: const Icon(LucideIcons.imagePlay),
  );

  static final armoury = MyRoutes(
    name: 'Armoury',
    path: '/asus-armoury',
    screen: const ArmouryScreen(),
    icon: const Icon(LucideIcons.hexagon),
  );

  // --- App Related Routes ---
  static final settings = MyRoutes(
    name: 'App settings',
    path: '/app-settings',
    screen: const SettingsScreen(),
    icon: const Icon(LucideIcons.settings),
  );

  static final about = MyRoutes(
    name: 'About',
    path: '/about',
    screen: const AboutScreen(),
    icon: const Icon(LucideIcons.info),
  );

  /// Asus related routes.
  static final List<MyRoutes> asusRelated = [
    auraSync,
    fanCurves,
    power,
    animeMatrix,
    armoury,
  ];

  /// Utility routes related to application configuration and info.
  static final List<MyRoutes> appRelated = [settings, about];

  /// A complete list of every route defined in the application.
  /// Used for router initialization.
  static final List<MyRoutes> allPossible = [
    ...base,
    ...asusRelated,
    ...appRelated,
  ];

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return MainLayout(child: child);
          },
          routes: AppRoutes.allPossible
              .map(
                (route) => GoRoute(
                  path: route.path,
                  pageBuilder: (context, state) => CustomTransitionPage(
                    key: state.pageKey,
                    child: route.screen,
                    transitionDuration: const Duration(milliseconds: 250),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          return Stack(
                            children: [
                              Container(
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                              ),
                              SlideTransition(
                                position:
                                    Tween<Offset>(
                                      begin: const Offset(-0.03, 0.0),
                                      end: Offset.zero,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOut,
                                      ),
                                    ),
                                child: child,
                              ),
                            ],
                          );
                        },
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

/// Utility function to get the internationalized name of a route.
///
/// Mapping is done by [route.path] to allow dynamic localization
/// updates based on the current context.
String getIntlNameRoute({
  required MyRoutes route,
  required AppLocalizations localizations,
}) {
  final Map<String, String> pathToString = {
    '/': localizations.screen_home,
    '/gpu-settings': localizations.screen_gpu_settings,
    '/app-settings': localizations.settings_screen_title,
    '/about': localizations.screen_about,
    '/asus-arura-sync': localizations.screen_arura_sync,
    '/asus-fan-curves': localizations.fan_curve_screen_title,
    '/asus-power': localizations.power_screen_title,
    '/asus-anime-matrix': localizations.screen_anime_matrix,
    '/asus-armoury': localizations.screen_armoury,
  };
  return pathToString[route.path] ?? route.name;
}

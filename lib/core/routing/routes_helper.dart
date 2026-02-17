import 'package:flutter/material.dart';
import 'package:rufcc/features/about/presentation/about_screen.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:rufcc/vendor/asus/features/anime_matrix/presentation/anime_matrix_screen.dart';
import 'package:rufcc/features/settings/presentation/settings_screen.dart';
import 'package:rufcc/vendor/asus/features/armoury/presentation/armoury_screen.dart';
import 'package:rufcc/vendor/asus/features/aura/presentation/aura_screen.dart';
import 'package:rufcc/vendor/asus/features/fan/presentation/fan_screen.dart';
import 'package:rufcc/features/gpu/presentation/gpu_screen.dart';
import 'package:rufcc/features/home/presentation/home_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/features/power/presentation/power_screen.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class MyRoutes {
  MyRoutes({
    required this.name,
    required this.path,
    required this.screen,
    required this.icon,
  });

  String name;
  String path;
  Widget screen;
  Icon icon;
}

// General routes
List<MyRoutes> _routes = [
  MyRoutes(
    name: 'Home',
    path: '/',
    screen: const HomeScreen(),
    icon: const Icon(LucideIcons.house),
  ),
  MyRoutes(
    name: 'Gpu settings',
    path: '/gpu-settings',
    screen: const GpuScreen(),
    icon: const Icon(LucideIcons.gpu),
  ),
];

// App related routes
List<MyRoutes> _lastRoutes = [
  MyRoutes(
    name: 'App settings',
    path: '/app-settings',
    screen: const SettingsScreen(),
    icon: const Icon(LucideIcons.settings),
  ),
  MyRoutes(
    name: 'About',
    path: '/about',
    screen: const AboutScreen(),
    icon: const Icon(LucideIcons.info),
  ),
];

List<MyRoutes>? getOEMRoutes() {
  // Here insert specific routes by model
  final signal = rust.SystemInfoSignal.latestRustSignal?.message;
  if (signal == null) {
    return null; // make dart linter happy
  }
  // Add Asus specific routes
  if (signal.vendor.oem == OEM.asus) {
    return getAsusRoutes();
  }
  return null;
}

List<MyRoutes> getInitialRoutes() {
  return _routes;
}

List<MyRoutes> getFinalRoutes() {
  return _lastRoutes;
}

List<MyRoutes> getFullPossibleRoutes() {
  // Return every possible route that the app might have
  // This is used for GoRouter initialization
  return [
    // General routes
    ..._routes,
    // Asus features
    _auraSyncRoute,
    _fanCurvesRoute,
    _powerRoute,
    _animeMatrixRoute,
    _armouryRoute,
    // App related routes
    ..._lastRoutes,
  ];
}

List<MyRoutes> getAllRoutes() {
  // Add Oem specific routes
  final oemRoutes = getOEMRoutes();
  final allRoutes = _routes.toList();
  if (oemRoutes != null) {
    allRoutes.addAll(oemRoutes);
  }

  // Add last routes
  allRoutes.addAll(_lastRoutes);

  return allRoutes;
}

String getIntlNameRoute(MyRoutes route, BuildContext context) {
  final localizations = AppLocalizations.of(context)!;
  final Map<String, String> pathToString = {
    '/': localizations.screen_home,
    '/gpu-settings': localizations.screen_gpu_settings,
    '/app-settings': localizations.screen_app_settings,
    '/about': localizations.screen_about,
    '/asus-arura-sync': localizations.screen_arura_sync,
    '/asus-fan-curves': localizations.screen_fan_curves,
    '/asus-power': localizations.screen_power,
    '/asus-anime-matrix': localizations.screen_anime_matrix,
    '/asus-armoury': localizations.screen_armoury,
  };
  return pathToString[route.path] ?? route.name;
}

////////////////// Asus related routes ////////////////////

final _auraSyncRoute = MyRoutes(
  name: 'Arura sync',
  path: '/asus-arura-sync',
  screen: const AuraScreen(),
  icon: const Icon(LucideIcons.keyboard),
);

final _fanCurvesRoute = MyRoutes(
  name: 'Fan curves',
  path: '/asus-fan-curves',
  screen: const FanScreen(),
  icon: const Icon(LucideIcons.fan),
);

final _powerRoute = MyRoutes(
  name: 'Power',
  path: '/asus-power',
  screen: const PowerSettingsScreen(),
  icon: const Icon(LucideIcons.batteryCharging),
);

final _animeMatrixRoute = MyRoutes(
  name: 'AniMe matrix',
  path: '/asus-anime-matrix',
  screen: const AnimeMatrixScreen(),
  icon: const Icon(LucideIcons.imagePlay),
);
final _armouryRoute = MyRoutes(
  name: 'Armoury',
  path: '/asus-armoury',
  screen: const ArmouryScreen(),
  icon: const Icon(LucideIcons.hexagon),
);

List<MyRoutes> getAsusRoutes() {
  final List<MyRoutes> asusFeaturesSupported = [];
  // At this point rust should be loaded on flutter
  final asusStatusSignal = rust.AsusStatusSignal.latestRustSignal?.message;
  if (asusStatusSignal == null || !asusStatusSignal.isAsusdEnabled) {
    return asusFeaturesSupported;
  }

  // Add features if supported
  if (asusStatusSignal.interfaces.contains(AsusdInterfacesNames.aura)) {
    asusFeaturesSupported.add(_auraSyncRoute);
  }

  if (asusStatusSignal.interfaces.contains(AsusdInterfacesNames.fanCurves)) {
    asusFeaturesSupported.add(_fanCurvesRoute);
  }

  if (asusStatusSignal.interfaces.contains(AsusdInterfacesNames.platform)) {
    asusFeaturesSupported.add(_powerRoute);
  }

  if (asusStatusSignal.interfaces.contains(AsusdInterfacesNames.asusArmoury)) {
    asusFeaturesSupported.add(_armouryRoute);
  }

  if (asusStatusSignal.interfaces.contains(AsusdInterfacesNames.animeMatrix)) {
    asusFeaturesSupported.add(_animeMatrixRoute);
  }

  return asusFeaturesSupported;
}

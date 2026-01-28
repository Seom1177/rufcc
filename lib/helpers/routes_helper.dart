import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/features/about/presentation/about_screen.dart';
import 'package:rufcc/features/fan/presentation/fan_screen.dart';
import 'package:rufcc/features/gpu/presentation/gpu_screen.dart';
import 'package:rufcc/features/home/presentation/home_screen.dart';
import 'package:rufcc/features/power/presentation/power_screen.dart';
import 'package:rufcc/features/settings/presentation/settings_screen.dart';
import 'package:rufcc/src/bindings/bindings.dart' as rust;
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/anime_matrix/presentation/anime_matrix_screen.dart';
import 'package:rufcc/vendor/asus/features/armoury/presentation/armoury_screen.dart';
import 'package:rufcc/vendor/asus/features/aura/presentation/aura_screen.dart';

class MyRoutes {
  MyRoutes({
    required this.name,
    required this.path,
    required this.screen,
    required this.icon,
  });

  final String name;
  final String path;
  final Widget screen;
  final Icon icon;
}

// This are generics routes, all laptops shoud support these.
List<MyRoutes> _routes = [
  MyRoutes(
    name: 'Home',
    path: '/',
    screen: const HomeScreen(),
    icon: const Icon(LucideIcons.house),
  ),
];

// This are last routes, they will be added at the end of the routes list.
List<MyRoutes> _lastRoutes = [
  MyRoutes(
    name: 'Gpu settings',
    path: '/gpu-settings',
    screen: const GpuScreen(),
    icon: const Icon(LucideIcons.gpu),
  ),
  MyRoutes(
    name: 'Power',
    path: '/power',
    screen: const PowerSettingsScreen(),
    icon: const Icon(LucideIcons.batteryCharging),
  ),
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

List<MyRoutes>? getOEMRoutes([rust.SystemInfoSignal? systemInfo]) {
  // Here insert specific routes by model
  final signal = systemInfo;
  if (signal == null) {
    return null; // make dart linter happy
  }
  // Add Asus specific routes
  if (signal.vendor.oem == OEM.asus) {
    return getAsusRoutes();
  }
  return null;
}

List<MyRoutes> getBaseRoutes() {
  return [..._routes, ..._lastRoutes];
}

List<MyRoutes> getFullPossibleRoutes() {
  // Return every possible route that the app might have
  // This is used for GoRouter initialization
  return [
    ..._routes,
    MyRoutes(
      name: 'Arura sync',
      path: '/arura-sync',
      screen: const AuraScreen(),
      icon: const Icon(LucideIcons.keyboard),
    ),
    MyRoutes(
      name: 'AniMe matrix',
      path: '/anime-matrix',
      screen: const AnimeMatrixScreen(),
      icon: const Icon(LucideIcons.imagePlay),
    ),
    MyRoutes(
      name: 'Armoury',
      path: '/armoury',
      screen: const ArmouryScreen(),
      icon: const Icon(LucideIcons.fan),
    ),
    MyRoutes(
      name: 'Fan curves',
      path: '/fan-curves',
      screen: const FanScreen(),
      icon: const Icon(LucideIcons.hexagon),
    ),
    ..._lastRoutes,
  ];
}

List<MyRoutes> getAllRoutes([rust.SystemInfoSignal? systemInfo]) {
  // Add Oem specific routes
  final oemRoutes = getOEMRoutes(systemInfo);
  final allRoutes = _routes.toList();
  if (oemRoutes != null) {
    allRoutes.addAll(oemRoutes);
  }

  // Add last routes
  allRoutes.addAll(_lastRoutes);

  return allRoutes;
}

List<MyRoutes>? getAsusRoutes() {
  // At this point rust should be loaded on flutter
  final asusStatusSignal = rust.AsusStatusSignal.latestRustSignal?.message;
  final asusFeaturesSignal = rust.AsusFeaturesSignal.latestRustSignal?.message;
  if (asusStatusSignal == null ||
      !asusStatusSignal.isInstalled ||
      asusFeaturesSignal == null) {
    return null;
  }

  final animeMatrixRoute = MyRoutes(
    name: 'AniMe matrix',
    path: '/anime-matrix',
    screen: const AnimeMatrixScreen(),
    icon: const Icon(LucideIcons.imagePlay),
  );
  final armouryRoute = MyRoutes(
    name: 'Armoury',
    path: '/armoury',
    screen: const ArmouryScreen(),
    icon: const Icon(LucideIcons.fan),
  );

  // standar features
  List<MyRoutes> features = [
    MyRoutes(
      name: 'Arura sync',
      path: '/arura-sync',
      screen: const AuraScreen(),
      icon: const Icon(LucideIcons.keyboard),
    ),
    MyRoutes(
      name: 'Fan curves',
      path: '/fan-curves',
      screen: const FanScreen(),
      icon: const Icon(LucideIcons.hexagon),
    ),
  ];

  // Add features if supported
  if (asusFeaturesSignal.armoury) {
    features = [armouryRoute, ...features];
  }

  if (asusFeaturesSignal.animeMatrix) {
    features = [animeMatrixRoute, ...features];
  }

  return features;
}

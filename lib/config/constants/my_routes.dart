import 'package:flutter/material.dart';
import 'package:rufcc/screens/about/about_screen.dart';
import 'package:rufcc/screens/anime/anime_matrix_screen.dart';
import 'package:rufcc/screens/app_settings/app_settings_screen.dart';
import 'package:rufcc/screens/armoury/armoury_screen.dart';
import 'package:rufcc/screens/aura/aura_screen.dart';
import 'package:rufcc/screens/fan/fan_screen.dart';
import 'package:rufcc/screens/gpu/app_settings_screen.dart';
import 'package:rufcc/screens/home/home_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/screens/power/app_settings_screen.dart';

class MyRoutes {
  String name;
  String path;
  Widget screen;
  Icon icon;

  MyRoutes({
    required this.name,
    required this.path,
    required this.screen,
    required this.icon,
  });
}

final List<MyRoutes> myRoutes = [
  MyRoutes(
    name: "Home",
    path: "/",
    screen: const HomeScreen(),
    icon: const Icon(LucideIcons.house),
  ),
  MyRoutes(
    name: "Arura sync",
    path: "/arura-sync",
    screen: const AuraScreen(),
    icon: const Icon(LucideIcons.keyboard),
  ),
  MyRoutes(
    name: "AniMe matrix",
    path: "/anime-matrix",
    screen: const AnimeMatrixScreen(),
    icon: const Icon(LucideIcons.imagePlay),
  ),
  MyRoutes(
    name: "Fan curves",
    path: "/fan-curves",
    screen: const FanScreen(),
    icon: const Icon(LucideIcons.hexagon),
  ),
    MyRoutes(
    name: "Armoury",
    path: "/armoury",
    screen: const ArmouryScreen(),
    icon: const Icon(LucideIcons.fan),
  ),
  MyRoutes(
    name: "Gpu settings",
    path: "/gpu-settings",
    screen: const GpuScreen(),
    icon: const Icon(LucideIcons.gpu),
  ),
  MyRoutes(
    name: "Power",
    path: "/power",
    screen: const PowerSettingsScreen(),
    icon: const Icon(LucideIcons.batteryCharging),
  ),
  MyRoutes(
    name: "App settings",
    path: "/app-settings",
    screen: const AppSettingsScreen(),
    icon: const Icon(LucideIcons.settings),
  ),
  MyRoutes(
    name: "About",
    path: "/about",
    screen: const AboutScreen(),
    icon: const Icon(LucideIcons.info),
  ),
];

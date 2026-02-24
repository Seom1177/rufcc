import 'package:flutter/material.dart';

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

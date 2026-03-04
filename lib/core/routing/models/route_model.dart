import 'package:flutter/material.dart';

class MyRoutes {
  MyRoutes({
    required this.name,
    required this.path,
    required this.screen,
    required this.icon,
    this.isEnabled = true,
  });

  final String name;
  final String path;
  final Widget screen;
  final Icon icon;
  final bool isEnabled;

  MyRoutes copyWith({bool? isEnabled}) {
    return MyRoutes(
      name: name,
      path: path,
      screen: screen,
      icon: icon,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rufcc/screens/app_settings/widgets/settings_theme_widget.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(spacing: 10, children: [SettingsThemeWidget()]);
  }
}

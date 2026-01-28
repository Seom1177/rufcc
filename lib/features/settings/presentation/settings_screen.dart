import 'package:flutter/material.dart';
import 'package:rufcc/features/settings/presentation/widgets/settings_theme_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(spacing: 10, children: [SettingsThemeWidget()]);
  }
}

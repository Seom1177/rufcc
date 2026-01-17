import 'package:flutter/material.dart';
import 'package:rufcc/screens/app_settings/widgets/settings_theme_widget.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  Column(
      spacing: 10,
      children: [
        Text('App Settings',
        style: Theme.of(context).textTheme.headlineMedium,),
        const SettingsThemeWidget()
      ],
    );
  }
}
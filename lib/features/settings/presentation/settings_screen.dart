import 'package:flutter/material.dart';
import 'package:rufcc/features/settings/presentation/widgets/accent_color_setting.dart';
import 'package:rufcc/features/settings/presentation/widgets/languaje_setting.dart';
import 'package:rufcc/features/settings/presentation/widgets/theme_setting.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/settings/presentation/widgets/tray_system.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          l10n.app_setting_app_appearance,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const ContainerRufcc(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              // Theme
              ThemeSetting(),
              Divider(),

              // Accent color
              AccentColorSetting(),
              Divider(),

              // Language Settings
              LanguageSetting(),
              Divider(),

              // System Tray
              TraySystemSettings(),
            ],
          ),
        ),
      ],
    );
  }
}

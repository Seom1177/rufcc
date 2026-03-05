import 'package:flutter/material.dart';
import 'package:rufcc/features/settings/view/widgets/accent_color_setting.dart';
import 'package:rufcc/features/settings/view/widgets/languaje_setting.dart';
import 'package:rufcc/features/settings/view/widgets/theme_setting.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/settings/view/widgets/tray_system.dart';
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
          l10n.settings_section_appearance_label,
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
            ],
          ),
        ),
        const SizedBox(height: 10),
        SelectableText(
          l10n.settings_section_system_label,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const ContainerRufcc(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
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

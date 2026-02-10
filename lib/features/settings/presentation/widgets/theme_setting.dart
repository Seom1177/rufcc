import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class ThemeSetting extends StatefulWidget {
  const ThemeSetting({super.key});

  @override
  State<ThemeSetting> createState() => _ThemeSettingState();
}

class _ThemeSettingState extends State<ThemeSetting> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appSettingsSignal = rust.AppSettingsSignal.latestRustSignal?.message;
    if (appSettingsSignal == null) {
      return const Center(child: CircularProgressIndicator());
    }

    //localization
    final String textSelectTheme = AppLocalizations.of(
      context,
    )!.app_setting_select_theme_label;
    final String lightText = AppLocalizations.of(context)!.light;
    final String darkText = AppLocalizations.of(context)!.dark;
    final String systemText = AppLocalizations.of(context)!.system;
    // app settings
    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final currentMode = appSettingsSignal.mode;

    void onChangeDropdownMenu(rust.ThemeMode? value) {
      if (value == null) return;
      setState(() {
        changeAppsSettings(mode: value);
      });
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SelectableText(
          textSelectTheme,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu<rust.ThemeMode>(
          initialSelection: currentMode,
          onSelected: onChangeDropdownMenu,
          leadingIcon: Icon(
            currentMode == rust.ThemeMode.system
                ? (isDarkSystem ? LucideIcons.moon : LucideIcons.sun)
                : (currentMode == rust.ThemeMode.light
                      ? LucideIcons.sun
                      : LucideIcons.moon),
          ),
          dropdownMenuEntries: <DropdownMenuEntry<rust.ThemeMode>>[
            DropdownMenuEntry(
              value: rust.ThemeMode.system,
              label: systemText,
              leadingIcon: Icon(
                isDarkSystem ? LucideIcons.moon : LucideIcons.sun,
              ),
            ),
            DropdownMenuEntry(
              value: rust.ThemeMode.light,
              label: lightText,
              leadingIcon: const Icon(LucideIcons.sun),
            ),
            DropdownMenuEntry(
              value: rust.ThemeMode.dark,
              label: darkText,
              leadingIcon: const Icon(LucideIcons.moon),
            ),
          ],
        ),
      ],
    );
  }
}

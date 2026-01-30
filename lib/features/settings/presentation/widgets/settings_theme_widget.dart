import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/helpers/color_helper.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:rufcc/core/widgets/container_rufcc.dart';

class SettingsThemeWidget extends StatelessWidget {
  const SettingsThemeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;

    return StreamBuilder(
      stream: rust.AppSettingsSignal.rustSignalStream,
      builder: (context, snapshot) {
        final appSettingsSignal =
            snapshot.data?.message ??
            rust.AppSettingsSignal.latestRustSignal?.message;

        final currentMode = appSettingsSignal?.mode ?? rust.ThemeMode.system;
        final currentSeedColor = appSettingsSignal != null
            ? Color(appSettingsSignal.accentColor)
            : Colors.blue;

        void onChangeDropdownMenu(rust.ThemeMode? value) {
          if (value == null) return;
          rust.SetAppSettings(
            mode: value,
            accentColor: currentSeedColor.toARGB32(),
            isSystemLanguage: appSettingsSignal?.isSystemLanguage ?? true,
            language: appSettingsSignal?.language ?? 'en',
          ).sendSignalToRust();
        }

        final String textSelectTheme = AppLocalizations.of(
          context,
        )!.app_setting_select_theme_label;
        final String textSelectAccentColor = AppLocalizations.of(
          context,
        )!.app_setting_select_accent_color_label;

        final String lightText = AppLocalizations.of(context)!.light;
        final String darkText = AppLocalizations.of(context)!.dark;
        final String systemText = AppLocalizations.of(context)!.system;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            // Theme
            ContainerRufcc(
              child: Row(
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
                    dropdownMenuEntries: <DropdownMenuEntry<rust.ThemeMode>>[
                      DropdownMenuEntry(
                        value: rust.ThemeMode.system,
                        label:
                            '$systemText (${isDarkSystem ? darkText : lightText})',
                      ),
                      DropdownMenuEntry(
                        value: rust.ThemeMode.light,
                        label: lightText,
                      ),
                      DropdownMenuEntry(
                        value: rust.ThemeMode.dark,
                        label: darkText,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Accent color
            ContainerRufcc(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SelectableText(
                    textSelectAccentColor,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  StyledDropdownMenu<Color>(
                    initialSelection: Colors.primaries.firstWhere(
                      (c) => c.toARGB32() == currentSeedColor.toARGB32(),
                      orElse: () => Colors.blue,
                    ),
                    onSelected: (color) {
                      if (color != null) {
                        rust.SetAppSettings(
                          mode: currentMode,
                          accentColor: color.toARGB32(),
                          isSystemLanguage:
                              appSettingsSignal?.isSystemLanguage ?? true,
                          language: appSettingsSignal?.language ?? 'en',
                        ).sendSignalToRust();
                      }
                    },
                    leadingIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: currentSeedColor,
                      ),
                    ),
                    dropdownMenuEntries: Colors.primaries
                        .map(
                          (color) => DropdownMenuEntry<Color>(
                            value: color,
                            label: getColorName(color),
                            leadingIcon: CircleAvatar(
                              radius: 12,
                              backgroundColor: color,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

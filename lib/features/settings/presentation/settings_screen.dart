import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/widgets/loading_rufcc.dart';
import 'package:rufcc/helpers/color_helper.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:rufcc/core/widgets/container_rufcc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final appSettingsSignal = rust.AppSettingsSignal.latestRustSignal?.message;

    if (appSettingsSignal == null) {
      return const Center(child: LoadingRufcc());
    }
    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final currentMode = appSettingsSignal.mode;
    final currentSeedColor = Color(
      rust.AppSettingsSignal.latestRustSignal!.message.accentColor,
    );

    final String textSelectTheme = AppLocalizations.of(
      context,
    )!.app_setting_select_theme_label;
    final String textSelectAccentColor = AppLocalizations.of(
      context,
    )!.app_setting_select_accent_color_label;
    final String lightText = AppLocalizations.of(context)!.light;
    final String darkText = AppLocalizations.of(context)!.dark;
    final String systemText = AppLocalizations.of(context)!.system;

    void onChangeDropdownMenu(rust.ThemeMode? value) {
      if (value == null) return;
      setState(() {
        rust.SetAppSettings(
          mode: value,
          accentColor:
              rust.AppSettingsSignal.latestRustSignal!.message.accentColor,
          isSystemLanguage:
              rust.AppSettingsSignal.latestRustSignal!.message.isSystemLanguage,
          language: rust.AppSettingsSignal.latestRustSignal!.message.language,
        ).sendSignalToRust();
      });
    }

    return Column(
      spacing: 10,
      children: [
        ContainerRufcc(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 10,
            children: [
              // Theme
              Row(
                mainAxisAlignment: .start,
                children: [
                  SelectableText(
                    textSelectTheme,
                    style: const TextStyle(fontWeight: .bold),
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
              ),
              const Divider(),

              // Accent color
              Row(
                mainAxisAlignment: .start,
                children: [
                  SelectableText(
                    textSelectAccentColor,
                    style: const TextStyle(fontWeight: .bold),
                  ),
                  const Spacer(),
                  StyledDropdownMenu<Color>(
                    initialSelection: Colors.primaries.firstWhere(
                      (c) => c.toARGB32() == currentSeedColor.toARGB32(),
                      orElse: () => Colors.blue,
                    ),
                    onSelected: (color) {
                      setState(() {
                        if (color != null) {
                          rust.SetAppSettings(
                            mode: rust
                                .AppSettingsSignal
                                .latestRustSignal!
                                .message
                                .mode,
                            accentColor: color.toARGB32(),
                            isSystemLanguage: rust
                                .AppSettingsSignal
                                .latestRustSignal!
                                .message
                                .isSystemLanguage,
                            language: rust
                                .AppSettingsSignal
                                .latestRustSignal!
                                .message
                                .language,
                          ).sendSignalToRust();
                        }
                      });
                    },
                    leadingIcon: Padding(
                      padding: const .all(8.0),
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
              const Divider(),

              // Language Settings
              Row(
                mainAxisAlignment: .start,
                children: [
                  SelectableText(
                    AppLocalizations.of(
                      context,
                    )!.app_setting_select_language_label,
                    style: const TextStyle(fontWeight: .bold),
                  ),
                  const Spacer(),
                  StyledDropdownMenu<String>(
                    initialSelection: appSettingsSignal.isSystemLanguage
                        ? 'System'
                        : appSettingsSignal.language,
                    onSelected: (language) {
                      if (language == 'System') {
                        rust.SetAppSettings(
                          mode: rust
                              .AppSettingsSignal
                              .latestRustSignal!
                              .message
                              .mode,
                          accentColor: rust
                              .AppSettingsSignal
                              .latestRustSignal!
                              .message
                              .accentColor,
                          isSystemLanguage: true,
                          language: rust
                              .AppSettingsSignal
                              .latestRustSignal!
                              .message
                              .language,
                        ).sendSignalToRust();
                        return;
                      }
                      rust.SetAppSettings(
                        mode: rust
                            .AppSettingsSignal
                            .latestRustSignal!
                            .message
                            .mode,
                        accentColor: rust
                            .AppSettingsSignal
                            .latestRustSignal!
                            .message
                            .accentColor,
                        isSystemLanguage: false,
                        language: language!,
                      ).sendSignalToRust();
                    },
                    dropdownMenuEntries: [
                      DropdownMenuEntry<String>(
                        value: 'System',
                        label: systemText,
                      ),
                      ...L10n.all.map(
                        (language) => DropdownMenuEntry<String>(
                          value: language.languageCode,
                          label: getLanguageName(language.languageCode),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

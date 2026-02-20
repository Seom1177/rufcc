import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

/// Widget to select the application's theme mode (Light, Dark, System).
/// Reactive to AppSettingsService stream and Locale changes.
class ThemeSetting extends StatelessWidget {
  const ThemeSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AppSettingsService();
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<rust.AppSettingsSignal>(
      stream: service.settingsStream,
      initialData: service.latestSettings,
      builder: (context, snapshot) {
        final settings = snapshot.data;
        if (settings == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final isDarkSystem =
            SchedulerBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;

        final currentMode = settings.mode;

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SelectableText(
              l10n.app_setting_select_theme_label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            // Using a Key based on language forces the dropdown to rebuild
            // and refresh its labels when the locale changes.
            StyledDropdownMenu<rust.ThemeMode>(
              key: ValueKey(
                'theme_dropdown_${settings.language}_${settings.isSystemLanguage}',
              ),
              initialSelection: currentMode,
              onSelected: (value) {
                if (value != null) {
                  service.updateSettings(mode: value);
                }
              },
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
                  label: l10n.system,
                  leadingIcon: Icon(
                    isDarkSystem ? LucideIcons.moon : LucideIcons.sun,
                  ),
                ),
                DropdownMenuEntry(
                  value: rust.ThemeMode.light,
                  label: l10n.light,
                  leadingIcon: const Icon(LucideIcons.sun),
                ),
                DropdownMenuEntry(
                  value: rust.ThemeMode.dark,
                  label: l10n.dark,
                  leadingIcon: const Icon(LucideIcons.moon),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/settings/cubit/settings_cubit.dart';
import 'package:rufcc/core/settings/cubit/settings_state.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';

/// Widget to select the application's theme mode (Light, Dark, System).
/// Reactive to SettingsCubit state and Locale changes.
class ThemeSetting extends StatelessWidget {
  const ThemeSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<SettingsCubit>().state;

    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;

    final currentMode = state.themeMode;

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
        StyledDropdownMenu<AppThemeMode>(
          key: ValueKey('theme_dropdown_${state.language ?? "system"}'),
          initialSelection: currentMode,
          onSelected: (value) {
            if (value != null) {
              context.read<SettingsCubit>().updateThemeMode(value);
            }
          },
          leadingIcon: Icon(
            currentMode == AppThemeMode.system
                ? (isDarkSystem ? LucideIcons.moon : LucideIcons.sun)
                : (currentMode == AppThemeMode.light
                      ? LucideIcons.sun
                      : LucideIcons.moon),
          ),
          dropdownMenuEntries: <DropdownMenuEntry<AppThemeMode>>[
            DropdownMenuEntry(
              value: AppThemeMode.system,
              label: l10n.system,
              leadingIcon: Icon(
                isDarkSystem ? LucideIcons.moon : LucideIcons.sun,
              ),
            ),
            DropdownMenuEntry(
              value: AppThemeMode.light,
              label: l10n.light,
              leadingIcon: const Icon(LucideIcons.sun),
            ),
            DropdownMenuEntry(
              value: AppThemeMode.dark,
              label: l10n.dark,
              leadingIcon: const Icon(LucideIcons.moon),
            ),
          ],
        ),
      ],
    );
  }
}

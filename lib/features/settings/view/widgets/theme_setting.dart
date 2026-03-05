import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/cubit/language_cubit.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/theme/cubit/theme_cubit.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';

/// Widget to select the application's theme mode (Light, Dark, System).
/// Reactive to SettingsCubit state and Locale changes.
class ThemeSetting extends StatelessWidget {
  const ThemeSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stateTheme = context.watch<ThemeCubit>().state;

    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;

    final currentMode = stateTheme.themeMode;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                l10n.settings_theme_label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                l10n.settings_theme_desc,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Using a Key based on language forces the dropdown to rebuild
        // and refresh its labels when the locale changes.
        StyledDropdownMenu<ThemeMode>(
          key: ValueKey(
            'theme_dropdown_${context.watch<LanguageCubit>().state.language}',
          ),
          initialSelection: currentMode,
          onSelected: (value) {
            if (value != null) {
              context.read<ThemeCubit>().updateThemeMode(value);
            }
          },
          leadingIcon: Icon(
            currentMode == ThemeMode.system
                ? (isDarkSystem ? LucideIcons.moon : LucideIcons.sun)
                : (currentMode == ThemeMode.light
                      ? LucideIcons.sun
                      : LucideIcons.moon),
          ),
          dropdownMenuEntries: <DropdownMenuEntry<ThemeMode>>[
            DropdownMenuEntry(
              value: ThemeMode.system,
              label: l10n.settings_theme_option_system,
              leadingIcon: Icon(
                isDarkSystem ? LucideIcons.moon : LucideIcons.sun,
              ),
            ),
            DropdownMenuEntry(
              value: ThemeMode.light,
              label: l10n.settings_theme_option_light,
              leadingIcon: const Icon(LucideIcons.sun),
            ),
            DropdownMenuEntry(
              value: ThemeMode.dark,
              label: l10n.settings_theme_option_dark,
              leadingIcon: const Icon(LucideIcons.moon),
            ),
          ],
        ),
      ],
    );
  }
}

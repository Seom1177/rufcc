import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';

/// Widget to select the application's display language.
/// Reactive to SettingsCubit state and Locale changes.
class LanguageSetting extends StatelessWidget {
  const LanguageSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SelectableText(
              l10n.app_setting_select_language_label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            // Using a Key forced rebuild when language changes to 'System' toggle
            StyledDropdownMenu<String>(
              key: ValueKey('lang_dropdown_${state.language ?? "system"}'),
              initialSelection: state.language ?? 'System',
              onSelected: (language) {
                if (language == 'System') {
                  context.read<SettingsCubit>().updateLanguage(null);
                } else if (language != null) {
                  context.read<SettingsCubit>().updateLanguage(language);
                }
              },
              dropdownMenuEntries: [
                DropdownMenuEntry<String>(value: 'System', label: l10n.system),
                ...L10n.all.map(
                  (language) => DropdownMenuEntry<String>(
                    value: language.languageCode,
                    label: getLanguageName(language.languageCode),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

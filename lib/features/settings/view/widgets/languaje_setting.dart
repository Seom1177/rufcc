import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/l10n/cubit/language_cubit.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/l10n/l10n.dart';

/// Widget to select the application's display language.
/// Reactive to SettingsCubit state and Locale changes.
class LanguageSetting extends StatelessWidget {
  const LanguageSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<LanguageCubit>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                l10n.settings_language_label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                l10n.settings_language_desc,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Using a Key forced rebuild when language changes to 'System' toggle
        StyledDropdownMenu<String>(
          key: ValueKey('language_dropdown_${state.language}'),
          initialSelection: state.isSystem ? 'System' : state.language,
          onSelected: (language) {
            if (language == 'System') {
              context.read<LanguageCubit>().setLanguage(
                language: WidgetsBinding
                    .instance
                    .platformDispatcher
                    .locale
                    .languageCode,
                isSystem: true,
              );
            } else if (language != null) {
              context.read<LanguageCubit>().setLanguage(
                language: language,
                isSystem: false,
              );
            }
          },
          dropdownMenuEntries: [
            DropdownMenuEntry<String>(
              value: 'System',
              label: l10n.settings_theme_option_system,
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
    );
  }
}

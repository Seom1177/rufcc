import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

/// Widget to select the application's display language.
/// Reactive to AppSettingsService stream and Locale changes.
class LanguageSetting extends StatelessWidget {
  const LanguageSetting({super.key});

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
              key: ValueKey(
                'lang_dropdown_${settings.language}_${settings.isSystemLanguage}',
              ),
              initialSelection: settings.isSystemLanguage
                  ? 'System'
                  : settings.language,
              onSelected: (language) {
                if (language == 'System') {
                  service.updateSettings(isSystemLanguage: true);
                } else if (language != null) {
                  service.updateSettings(
                    isSystemLanguage: false,
                    language: language,
                  );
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

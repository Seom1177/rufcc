import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/l10n/l10n.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class LanguageSetting extends StatelessWidget {
  const LanguageSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final appSettingsSignal = rust.AppSettingsSignal.latestRustSignal?.message;
    if (appSettingsSignal == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final String systemText = AppLocalizations.of(context)!.system;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SelectableText(
          AppLocalizations.of(context)!.app_setting_select_language_label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu<String>(
          initialSelection: appSettingsSignal.isSystemLanguage
              ? 'System'
              : appSettingsSignal.language,
          onSelected: (language) {
            if (language == 'System') {
              changeAppsSettings(isSystemLanguage: true);
              return;
            }
            changeAppsSettings(isSystemLanguage: false, language: language);
          },
          dropdownMenuEntries: [
            DropdownMenuEntry<String>(value: 'System', label: systemText),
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

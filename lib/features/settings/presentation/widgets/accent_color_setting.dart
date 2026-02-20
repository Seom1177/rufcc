import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/core/utils/color_utils.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

/// Widget to select the application's accent (seed) color.
/// Reactive to AppSettingsService stream.
class AccentColorSetting extends StatelessWidget {
  const AccentColorSetting({super.key});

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

        final currentSeedColor = Color(settings.accentColor);

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SelectableText(
              l10n.app_setting_select_accent_color_label,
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
                  service.updateSettings(accentColor: color.toARGB32());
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
        );
      },
    );
  }
}

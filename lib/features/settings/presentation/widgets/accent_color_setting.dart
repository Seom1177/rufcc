import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/service/settings_service.dart';
import 'package:rufcc/helpers/color_helper.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class AccentColorSetting extends StatefulWidget {
  const AccentColorSetting({super.key});

  @override
  State<AccentColorSetting> createState() => _AccentColorSettingState();
}

class _AccentColorSettingState extends State<AccentColorSetting> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appSettingsSignal = rust.AppSettingsSignal.latestRustSignal?.message;
    if (appSettingsSignal == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final currentSeedColor = Color(
      rust.AppSettingsSignal.latestRustSignal!.message.accentColor,
    );

    final String textSelectAccentColor = AppLocalizations.of(
      context,
    )!.app_setting_select_accent_color_label;
    return Row(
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
            setState(() {
              if (color != null) {
                changeAppsSettings(accentColor: color.toARGB32());
              }
            });
          },
          leadingIcon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(radius: 12, backgroundColor: currentSeedColor),
          ),
          dropdownMenuEntries: Colors.primaries
              .map(
                (color) => DropdownMenuEntry<Color>(
                  value: color,
                  label: getColorName(color),
                  leadingIcon: CircleAvatar(radius: 12, backgroundColor: color),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

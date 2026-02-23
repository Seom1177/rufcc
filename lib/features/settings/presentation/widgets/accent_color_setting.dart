import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/settings_state.dart';
import 'package:rufcc/core/utils/color_utils.dart';
import 'package:rufcc/l10n/app_localizations.dart';

/// Widget to select the application's accent (seed) color.
/// Reactive to SettingsCubit state.
class AccentColorSetting extends StatelessWidget {
  const AccentColorSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final currentSeedColor = Color(state.accentColor);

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
                  context.read<SettingsCubit>().updateAccentColor(
                    color.toARGB32(),
                  );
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

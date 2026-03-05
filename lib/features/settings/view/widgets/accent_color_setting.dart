import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/theme/cubit/theme_cubit.dart';
import 'package:rufcc/core/theme/utils/color_utils.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';

/// Widget to select the application's accent (seed) color.
/// Reactive to SettingsCubit state.
class AccentColorSetting extends StatelessWidget {
  const AccentColorSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<ThemeCubit>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                l10n.settings_accent_color_label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                l10n.settings_accent_color_desc,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        StyledDropdownMenu<Color>(
          initialSelection: Colors.primaries.firstWhere(
            (c) => c.toARGB32() == state.seedColor,
            orElse: () => Colors.blue,
          ),
          onSelected: (color) {
            if (color != null) {
              context.read<ThemeCubit>().updateAccentColor(color.toARGB32());
            }
          },
          leadingIcon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              radius: 12,
              backgroundColor: Color(state.seedColor),
            ),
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

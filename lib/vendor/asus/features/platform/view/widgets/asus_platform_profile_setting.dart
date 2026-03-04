import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';

class AsusPlatformProfileSetting extends StatelessWidget {
  const AsusPlatformProfileSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final RufPlatformProfile state = context.select(
      (AsusPlatformCubit bloc) => bloc.state.platformProfile!.platformProfile!,
    );

    return Row(
      spacing: 16,
      children: [
        SelectableText(
          l10n.power_settings_label_platform_profile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu(
          leadingIcon: Icon(
            state == RufPlatformProfile.performance
                ? LucideIcons.gauge
                : state == RufPlatformProfile.balanced
                ? LucideIcons.scale
                : LucideIcons.leaf,
          ),
          initialSelection: state,
          onSelected: (value) {
            if (value != null) {
              context.read<AsusPlatformCubit>().setPlatformProfile(value);
            }
          },
          dropdownMenuEntries: [
            DropdownMenuEntry(
              leadingIcon: const Icon(LucideIcons.gauge),
              value: RufPlatformProfile.performance,
              label: l10n.power_settings_platform_profile_performance,
            ),
            DropdownMenuEntry(
              leadingIcon: const Icon(LucideIcons.scale),
              value: RufPlatformProfile.balanced,
              label: l10n.power_settings_platform_profile_balanced,
            ),
            DropdownMenuEntry(
              leadingIcon: const Icon(LucideIcons.leaf),
              value: RufPlatformProfile.lowPower,
              label: l10n.power_settings_platform_profile_low_power,
            ),
          ],
        ),
      ],
    );
  }
}

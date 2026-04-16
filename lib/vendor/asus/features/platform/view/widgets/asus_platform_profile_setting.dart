import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';
import 'package:rufcc/vendor/asus/features/platform/utils/platform_extensions.dart';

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
          l10n.power_platform_profile_label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu(
          leadingIcon: Icon(state.icon),
          initialSelection: state,
          onSelected: (value) {
            if (value != null) {
              context.read<AsusPlatformCubit>().setPlatformProfile(value);
            }
          },
          dropdownMenuEntries: [
            for (final e in RufPlatformProfile.values)
              if (e != RufPlatformProfile.custom)
                DropdownMenuEntry(
                  leadingIcon: Icon(e.icon),
                  value: e,
                  label: e.toLocalizedLabel(l10n),
                ),
          ],
        ),
      ],
    );
  }
}

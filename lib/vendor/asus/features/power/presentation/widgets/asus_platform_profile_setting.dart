import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/service/asus_platform_service.dart';

class AsusPlatformProfileSetting extends StatelessWidget {
  const AsusPlatformProfileSetting({super.key, required this.service});
  final AsusPlatformService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<AsusPlatformSignal>(
      stream: service.profileStream,
      initialData: service.latestProfile,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data;
        if (signal == null) {
          return Container();
        }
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
                signal.platformProfile == RufPlatformProfile.performance
                    ? LucideIcons.gauge
                    : signal.platformProfile == RufPlatformProfile.balanced
                    ? LucideIcons.scale
                    : LucideIcons.leaf,
              ),
              initialSelection: signal.platformProfile,
              onSelected: (value) {
                if (value != null) {
                  service.setPlatformProfile(value);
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
      },
    );
  }
}

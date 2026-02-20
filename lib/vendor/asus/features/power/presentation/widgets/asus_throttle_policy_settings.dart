import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/service/asus_platform_service.dart';

class AsusThrottlePolicySettings extends StatelessWidget {
  const AsusThrottlePolicySettings({super.key, required this.service});
  final AsusPlatformService service;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AsusPlatformThrottlePolicySignal>(
      stream: service.throttlePolicyStream,
      initialData: service.latestThrottlePolicy,
      builder: (context, snapshot) {
        final signal = snapshot.data;
        if (signal == null) {
          return Container();
        }

        final l10n = AppLocalizations.of(context)!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            // Throttle policy on AC
            _ThrottleRow(
              label: l10n.power_settings_label_throttle_policy_on_ac,
              isEnabled: signal.isAcEnabled!,
              currentProfile: signal.acProfile!,
              onEnabledChanged: (value) => service.setThrottleAcEnabled(value),
              onProfileChanged: (value) => service.setThrottleAcProfile(value),
              l10n: l10n,
            ),

            // Throttle policy on Battery
            const Divider(),
            _ThrottleRow(
              label: l10n.power_settings_label_throttle_policy_on_battery,
              isEnabled: signal.isBatteryEnabled!,
              currentProfile: signal.batteryProfile!,
              onEnabledChanged: (value) =>
                  service.setThrottleBatteryEnabled(value),
              onProfileChanged: (value) =>
                  service.setThrottleBatteryProfile(value),
              l10n: l10n,
            ),
          ],
        );
      },
    );
  }
}

/// Reusable row for AC / Battery throttle policy configuration.
class _ThrottleRow extends StatelessWidget {
  const _ThrottleRow({
    required this.label,
    required this.isEnabled,
    required this.currentProfile,
    required this.onEnabledChanged,
    required this.onProfileChanged,
    required this.l10n,
  });
  final String label;
  final bool isEnabled;
  final RufPlatformProfile currentProfile;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<RufPlatformProfile> onProfileChanged;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: isEnabled,
          onChanged: (value) {
            if (value != null) onEnabledChanged(value);
          },
        ),
        SelectableText(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu(
          enabled: isEnabled,
          leadingIcon: Icon(
            currentProfile == RufPlatformProfile.performance
                ? LucideIcons.gauge
                : currentProfile == RufPlatformProfile.balanced
                ? LucideIcons.scale
                : LucideIcons.leaf,
          ),
          initialSelection: currentProfile,
          onSelected: (value) {
            if (value != null) onProfileChanged(value);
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

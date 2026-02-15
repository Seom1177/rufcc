import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/config/contans.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/services/asus_throttle_policy_service.dart';

class AsusThrottlePolicySettings extends StatefulWidget {
  const AsusThrottlePolicySettings({super.key});

  @override
  State<AsusThrottlePolicySettings> createState() =>
      _AsusThrottlePolicySettingsState();
}

class _AsusThrottlePolicySettingsState
    extends State<AsusThrottlePolicySettings> {
  late Timer _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: timerInterval), (timer) {
      getAsusThrottlePolicy();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AsusPlatformThrottlePolicySignal.rustSignalStream,
      initialData: AsusPlatformThrottlePolicySignal.latestRustSignal,
      builder: (context, snapshot) {
        if (snapshot.data == null) {
          return Container();
        }

        final l10n = AppLocalizations.of(context)!;
        final signal = snapshot.data!.message;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            // Throttle policy on AC
            Row(
              children: [
                Checkbox(
                  value: signal.isAcEnabled,
                  onChanged: (value) {
                    setState(() {
                      setEnableACAsusPlatformThrottlePolicy(enable: value!);
                    });
                  },
                ),
                SelectableText(
                  l10n.power_settings_label_throttle_policy_on_ac,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                StyledDropdownMenu(
                  enabled: signal.isAcEnabled!,
                  leadingIcon: Icon(
                    signal.acProfile == RufPlatformProfile.performance
                        ? LucideIcons.gauge
                        : signal.acProfile == RufPlatformProfile.balanced
                        ? LucideIcons.scale
                        : LucideIcons.leaf,
                  ),
                  initialSelection: signal.acProfile,
                  onSelected: (value) {
                    setState(() {
                      setACProfileAsusPlatformThrottlePolicy(profile: value!);
                    });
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
            ),

            // Throttle policy on Battery
            const Divider(),
            Row(
              children: [
                Checkbox(
                  value: signal.isBatteryEnabled,
                  onChanged: (value) {
                    setState(() {
                      setEnableBatteryAsusPlatformThrottlePolicy(
                        enable: value!,
                      );
                    });
                  },
                ),
                SelectableText(
                  l10n.power_settings_label_throttle_policy_on_battery,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                StyledDropdownMenu(
                  enabled: signal.isBatteryEnabled!,
                  leadingIcon: Icon(
                    signal.batteryProfile == RufPlatformProfile.performance
                        ? LucideIcons.gauge
                        : signal.batteryProfile == RufPlatformProfile.balanced
                        ? LucideIcons.scale
                        : LucideIcons.leaf,
                  ),
                  initialSelection: signal.batteryProfile,
                  onSelected: (value) {
                    setState(() {
                      setBatteryProfileAsusPlatformThrottlePolicy(
                        profile: value!,
                      );
                    });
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
            ),
          ],
        );
      },
    );
  }
}

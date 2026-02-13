import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/config/contans.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/services/asus_platform_profile.dart';

class AsusPlatformProfileSetting extends StatefulWidget {
  const AsusPlatformProfileSetting({super.key});

  @override
  State<AsusPlatformProfileSetting> createState() =>
      _AsusPlatformProfileSettingState();
}

class _AsusPlatformProfileSettingState
    extends State<AsusPlatformProfileSetting> {
  late Timer _refreshTimer;

  @override
  void initState() {
    super.initState();

    // Regresh charge limit every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: timerInterval), (
      timer,
    ) {
      getAsusPlatformProfile();
    });
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder(
      stream: AsusPlatformSignal.rustSignalStream,
      initialData: AsusPlatformSignal.latestRustSignal,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data?.message;
        if (signal == null) {
          return Container();
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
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
                setState(() {
                  setAsusPlatformProfile(platformProfile: value!);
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
        );
      },
    );
  }
}

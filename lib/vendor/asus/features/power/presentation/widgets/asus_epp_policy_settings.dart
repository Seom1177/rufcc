import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/config/contans.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/services/asus_epp_policy_service.dart';

class AsusEppPolicySettings extends StatefulWidget {
  const AsusEppPolicySettings({super.key});

  @override
  State<AsusEppPolicySettings> createState() => _AsusEppPolicySettingsState();
}

class _AsusEppPolicySettingsState extends State<AsusEppPolicySettings> {
  late Timer _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: timerInterval), (timer) {
      getAsusEppPolicy();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder(
      stream: AsusPlatformEppPolicySignal.rustSignalStream,
      initialData: AsusPlatformEppPolicySignal.latestRustSignal,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data?.message;
        if (signal == null) {
          return Container();
        }
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            // Enable or disable EPP policy
            Row(
              children: [
                SelectableText(
                  l10n!.power_settings_label_epp_policy,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Switch(
                  value: signal.isEnabled!,
                  onChanged: (value) {
                    setState(() {
                      enableEppPolicy(isEnabled: value);
                    });
                  },
                ),
              ],
            ),
            if (signal.isEnabled!) const Divider(),
            if (signal.isEnabled!) _EppModes(signal: signal),
          ],
        );
      },
    );
  }
}

class _EppModes extends StatefulWidget {
  const _EppModes({required this.signal});
  final AsusPlatformEppPolicySignal? signal;

  @override
  State<_EppModes> createState() => _EppModesState();
}

class _EppModesState extends State<_EppModes> {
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        // Performance
        Row(
          children: [
            const Icon(LucideIcons.gauge),
            const SizedBox(width: 8),
            SelectableText(
              l10n.power_settings_label_epp_policy_performance,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.performance,
              onSelected: (value) {
                setState(() {
                  setEppPolicyPerformanceMode(mode: value!);
                });
              },
              dropdownMenuEntries: RufCPUEPP.values
                  .map((e) => DropdownMenuEntry(value: e, label: e.name))
                  .toList(),
            ),
          ],
        ),

        //balanced
        const Divider(),
        Row(
          children: [
            const Icon(LucideIcons.scale),
            const SizedBox(width: 8),
            SelectableText(
              l10n.power_settings_label_epp_policy_balanced,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.balanced,
              onSelected: (value) {
                setState(() {
                  setEppPolicyBalancedMode(mode: value!);
                });
              },
              dropdownMenuEntries: RufCPUEPP.values
                  .map((e) => DropdownMenuEntry(value: e, label: e.name))
                  .toList(),
            ),
          ],
        ),

        // Low power
        const Divider(),
        Row(
          children: [
            const Icon(LucideIcons.leaf),
            const SizedBox(width: 8),
            SelectableText(
              l10n.power_settings_label_epp_policy_low_power,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.lowPower,
              onSelected: (value) {
                setState(() {
                  setEppPolicyLowPowerMode(mode: value!);
                });
              },
              dropdownMenuEntries: RufCPUEPP.values
                  .map((e) => DropdownMenuEntry(value: e, label: e.name))
                  .toList(),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class AsusEppPolicySettings extends StatefulWidget {
  const AsusEppPolicySettings({super.key});

  @override
  State<AsusEppPolicySettings> createState() => _AsusEppPolicySettingsState();
}

class _AsusEppPolicySettingsState extends State<AsusEppPolicySettings> {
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
                      // TODO: implement set EPP policy
                    });
                  },
                ),
              ],
            ),

            signal.isEnabled! ? _EppModes(signal: signal) : Container(),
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
      spacing: 8,
      children: [
        // Performance
        const Divider(),
        Row(
          children: [
            SelectableText(
              l10n.power_settings_label_epp_policy_performance,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.performance,
              onSelected: (value) {
                setState(() {
                  // TODO: implement set EPP policy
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
            SelectableText(
              l10n.power_settings_label_epp_policy_balanced,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.balanced,
              onSelected: (value) {
                setState(() {
                  // TODO: implement set EPP policy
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
            SelectableText(
              l10n.power_settings_label_epp_policy_low_power,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            StyledDropdownMenu(
              initialSelection: widget.signal?.lowPower,
              onSelected: (value) {
                setState(() {
                  // TODO: implement set EPP policy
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

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/service/asus_platform_service.dart';

class AsusEppPolicySettings extends StatelessWidget {
  const AsusEppPolicySettings({super.key, required this.service});
  final AsusPlatformService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<AsusPlatformEppPolicySignal>(
      stream: service.eppPolicyStream,
      initialData: service.latestEppPolicy,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data;
        if (signal == null) {
          return Container();
        }
        return Column(
          spacing: 8,
          children: [
            // Enable or disable EPP policy
            Row(
              children: [
                SelectableText(
                  l10n.power_settings_label_epp_policy,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Switch(
                  value: signal.isEnabled!,
                  onChanged: (value) {
                    service.setEppEnabled(value);
                  },
                ),
              ],
            ),
            if (signal.isEnabled!) ...[
              const Divider(),
              _EppModeRow(
                icon: LucideIcons.gauge,
                label: l10n.power_settings_label_epp_policy_performance,
                currentMode: signal.performance,
                onChanged: (mode) => service.setEppPerformanceMode(mode),
              ),
              const Divider(),
              _EppModeRow(
                icon: LucideIcons.scale,
                label: l10n.power_settings_label_epp_policy_balanced,
                currentMode: signal.balanced,
                onChanged: (mode) => service.setEppBalancedMode(mode),
              ),
              const Divider(),
              _EppModeRow(
                icon: LucideIcons.leaf,
                label: l10n.power_settings_label_epp_policy_low_power,
                currentMode: signal.lowPower,
                onChanged: (mode) => service.setEppLowPowerMode(mode),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Reusable row for each EPP mode (Performance, Balanced, Low Power).
class _EppModeRow extends StatelessWidget {
  const _EppModeRow({
    required this.icon,
    required this.label,
    required this.currentMode,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final RufCPUEPP? currentMode;
  final ValueChanged<RufCPUEPP> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        SelectableText(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        StyledDropdownMenu(
          initialSelection: currentMode,
          onSelected: (value) {
            if (value != null) onChanged(value);
          },
          dropdownMenuEntries: RufCPUEPP.values
              .map((e) => DropdownMenuEntry(value: e, label: e.name))
              .toList(),
        ),
      ],
    );
  }
}

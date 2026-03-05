import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';
import 'package:rufcc/vendor/asus/features/platform/utils/platform_extensions.dart';

class AsusEppPolicySettings extends StatelessWidget {
  const AsusEppPolicySettings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.select(
      (AsusPlatformCubit bloc) => bloc.state.eppPolicy!,
    );
    final cubit = context.read<AsusPlatformCubit>();
    return Column(
      spacing: 8,
      children: [
        // Enable or disable EPP policy
        Row(
          children: [
            SelectableText(
              l10n.power_epp_status_label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Switch(
              value: state.isEnabled!,
              onChanged: (value) {
                cubit.setEppEnabled(value);
              },
            ),
          ],
        ),
        if (state.isEnabled!) ...[
          const Divider(),
          _EppModeRow(
            icon: LucideIcons.gauge,
            label: l10n.power_epp_performance_label,
            currentMode: state.performance,
            onChanged: (mode) => cubit.setEppPerformanceMode(mode),
          ),
          const Divider(),
          _EppModeRow(
            icon: LucideIcons.scale,
            label: l10n.power_epp_balanced_label,
            currentMode: state.balanced,
            onChanged: (mode) => cubit.setEppBalancedMode(mode),
          ),
          const Divider(),
          _EppModeRow(
            icon: LucideIcons.leaf,
            label: l10n.power_epp_low_power_label,
            currentMode: state.lowPower,
            onChanged: (mode) => cubit.setEppLowPowerMode(mode),
          ),
        ],
      ],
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
    final l10n = AppLocalizations.of(context)!;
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
              .map(
                (e) => DropdownMenuEntry(
                  value: e,
                  label: e.toLocalizedLabel(l10n),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

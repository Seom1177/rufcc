import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/power/presentation/widgets/charge_limit_setting.dart';
import 'package:rufcc/features/power/presentation/widgets/epp_policy_settings.dart';
import 'package:rufcc/features/power/presentation/widgets/platform_profile_setting.dart';
import 'package:rufcc/features/power/presentation/widgets/throttle_policy_settings.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/bindings.dart';

class PowerSettingsScreen extends StatelessWidget {
  const PowerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // too lazy to create a signal just to get the supported properties, see native/hub/src/vendor/asus/platform/mod.rs
    final signalChargeLimit = AsusPlatformChargeLimitSignal.latestRustSignal;
    final signalPlatformProfile =
        AsusPlatformChargeLimitSignal.latestRustSignal;
    if (signalChargeLimit == null && signalPlatformProfile == null) {
      return const Center(child: Text('Report to developer, this is a bug'));
    }

    return SingleChildScrollView(
      child: Column(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            l10n.power_settings_label,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),

          ContainerRufcc(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (signalChargeLimit != null)
                  // change limit battery
                  const ChargeLimitSetting(),
                if (signalChargeLimit != null) const Divider(),
                // Platform profile
                if (signalPlatformProfile != null)
                  const PlatformProfileSetting(),
              ],
            ),
          ),

          // Throttle policy
          if (signalPlatformProfile != null) const SizedBox(height: 8),
          if (signalPlatformProfile != null)
            SelectableText(
              l10n.power_settings_title_throttle_policy,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          if (signalPlatformProfile != null)
            const ContainerRufcc(child: ThrottlePolicySettings()),

          // EPP policy
          if (signalPlatformProfile != null) const SizedBox(height: 8),
          if (signalPlatformProfile != null)
            SelectableText(
              l10n.power_settings_title_epp_policy,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          if (signalPlatformProfile != null)
            const ContainerRufcc(child: EppPolicySettings()),
        ],
      ),
    );
  }
}

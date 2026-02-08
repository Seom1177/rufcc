import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/power/presentation/widgets/charge_limit_setting.dart';
import 'package:rufcc/features/power/presentation/widgets/epp_policy_settings.dart';
import 'package:rufcc/features/power/presentation/widgets/platform_profile_setting.dart';
import 'package:rufcc/features/power/presentation/widgets/throttle_policy_settings.dart';
import 'package:rufcc/l10n/app_localizations.dart';

class PowerSettingsScreen extends StatelessWidget {
  const PowerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Column(
        spacing: 8,
        crossAxisAlignment: .start,
        children: [
          // TODO: Detect features platform
          SelectableText(
            l10n.power_settings_label,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const ContainerRufcc(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                // change limit battery
                ChargeLimitSetting(),
                Divider(),
                // Platform profile
                PlatformProfileSetting(),
              ],
            ),
          ),

          // Throttle policy
          SelectableText(
            l10n.power_settings_title_throttle_policy,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const ContainerRufcc(child: ThrottlePolicySettings()),

          // EPP policy
          SelectableText(
            l10n.power_settings_title_epp_policy,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const ContainerRufcc(child: EppPolicySettings()),
        ],
      ),
    );
  }
}

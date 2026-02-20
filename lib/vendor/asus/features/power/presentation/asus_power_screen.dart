import 'package:flutter/material.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/vendor/asus/features/power/presentation/widgets/asus_charge_limit_setting.dart';
import 'package:rufcc/vendor/asus/features/power/presentation/widgets/asus_epp_policy_settings.dart';
import 'package:rufcc/vendor/asus/features/power/presentation/widgets/asus_platform_profile_setting.dart';
import 'package:rufcc/vendor/asus/features/power/presentation/widgets/asus_throttle_policy_settings.dart';
import 'package:rufcc/vendor/asus/features/power/service/asus_platform_service.dart';

class AsusPowerSettingsScreen extends StatefulWidget {
  const AsusPowerSettingsScreen({super.key});

  @override
  State<AsusPowerSettingsScreen> createState() =>
      _AsusPowerSettingsScreenState();
}

class _AsusPowerSettingsScreenState extends State<AsusPowerSettingsScreen> {
  final _service = AsusPlatformService();

  @override
  void initState() {
    super.initState();
    _service.refreshAll();
    _service.resumeRefreshTimer();
  }

  @override
  void dispose() {
    _service.stopRefreshTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final hasChargeLimit = _service.isChargeLimitSupported;
    final hasThrottlePolicy = _service.isThrottlePolicySupported;

    if (!hasChargeLimit && !hasThrottlePolicy) {
      return const Center(child: Text('Report to developer, this is a bug'));
    }

    return Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ContainerRufcc(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasChargeLimit) AsusChargeLimitSetting(service: _service),
              if (hasChargeLimit && hasThrottlePolicy) const Divider(),
              if (hasThrottlePolicy)
                AsusPlatformProfileSetting(service: _service),
            ],
          ),
        ),

        // Throttle policy
        if (hasThrottlePolicy) ...[
          const SizedBox(height: 8),
          SelectableText(
            l10n.power_settings_title_throttle_policy,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          ContainerRufcc(child: AsusThrottlePolicySettings(service: _service)),
        ],

        // EPP policy
        if (hasThrottlePolicy) ...[
          const SizedBox(height: 8),
          SelectableText(
            l10n.power_settings_title_epp_policy,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          ContainerRufcc(child: AsusEppPolicySettings(service: _service)),
        ],
      ],
    );
  }
}

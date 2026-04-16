import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/snackbar_rufcc.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';

import 'widgets/asus_charge_limit_setting.dart';
import 'widgets/asus_epp_policy_settings.dart';
import 'widgets/asus_platform_profile_setting.dart';
import 'widgets/asus_throttle_policy_settings.dart';
import '../cubit/extensions/platform_message_extension.dart';

class AsusPowerSettingsScreen extends StatelessWidget {
  const AsusPowerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AsusPlatformCubit(),
      child: BlocListener<AsusPlatformCubit, AsusPlatformState>(
        listener: (context, state) {
          final message = state.getLocalizedMessage(context);

          if (message != null) {
            showSnackBarRufcc(
              context: context,
              status: state.getStatus(),
              message: message,
            );
          }
        },
        child: const _AsusPlatformView(),
      ),
    );
  }
}

class _AsusPlatformView extends StatelessWidget {
  const _AsusPlatformView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool hasChargeLimit = context.select(
      (AsusPlatformCubit bloc) => bloc.state.isChargeLimitSupported,
    );
    final bool hasThrottlePolicy = context.select(
      (AsusPlatformCubit bloc) => bloc.state.isThrottlePolicySupported,
    );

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
              if (hasChargeLimit) const AsusChargeLimitSetting(),
              if (hasChargeLimit && hasThrottlePolicy) const Divider(),
              if (hasThrottlePolicy) const AsusPlatformProfileSetting(),
            ],
          ),
        ),

        // Throttle policy
        if (hasThrottlePolicy) ...[
          const SizedBox(height: 8),
          SelectableText(
            l10n.power_throttle_title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const ContainerRufcc(child: AsusThrottlePolicySettings()),
        ],

        // EPP policy
        if (hasThrottlePolicy) ...[
          const SizedBox(height: 8),
          SelectableText(
            l10n.power_epp_title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const ContainerRufcc(child: AsusEppPolicySettings()),
        ],
      ],
    );
  }
}

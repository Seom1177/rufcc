import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/snackbar_rufcc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/fan/bloc/asus_fan_bloc.dart';
import 'package:rufcc/vendor/asus/features/fan/bloc/extensions/fan_message_extension.dart';
import 'package:rufcc/vendor/asus/features/fan/view/widgets/asus_fan_curve_card.dart';

class AsusFanScreen extends StatelessWidget {
  const AsusFanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AsusFanBloc(),
      child: BlocListener<AsusFanBloc, AsusFanState>(
        listener: (context, state) {
          final message = state.getLocalizedMessage(context);
          if (message != null) {
            showSnackBarRufcc(
              context: context,
              status: state.lastOperation.status,
              message: message,
            );
          }
        },
        child: const _FanScreenContent(),
      ),
    );
  }
}

class _FanScreenContent extends StatelessWidget {
  const _FanScreenContent();
  @override
  Widget build(BuildContext context) {
    final state = context.select((AsusFanBloc bloc) => bloc.state);

    return Column(
      children: [
        const _ProfileSelector(),
        const SizedBox(height: 8),
        if (state.isMultiFanViewMode) const MultiFanViewMode(),

        if (!state.isMultiFanViewMode) const SingleFanViewMode(),
        const SizedBox(height: 8),
        const _BottomControls(),
      ],
    );
  }
}

class _ProfileSelector extends StatelessWidget {
  const _ProfileSelector();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = context.select((AsusFanBloc bloc) => bloc.state.profile);
    final bloc = context.read<AsusFanBloc>();
    return ContainerRufcc(
      child: Row(
        spacing: 16,
        children: [
          SelectableText(
            l10n.power_platform_profile_label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          StyledDropdownMenu(
            leadingIcon: Icon(
              profile == RufPlatformProfile.performance
                  ? LucideIcons.gauge
                  : profile == RufPlatformProfile.balanced
                  ? LucideIcons.scale
                  : LucideIcons.leaf,
            ),
            initialSelection: profile,
            onSelected: (value) {
              if (value != null) {
                bloc.add(AsusFanEventSetProfile(profile: value));
              }
            },
            dropdownMenuEntries: [
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.gauge),
                value: RufPlatformProfile.performance,
                label: l10n.power_platform_profile_performance,
              ),
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.scale),
                value: RufPlatformProfile.balanced,
                label: l10n.power_platform_profile_balanced,
              ),
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.leaf),
                value: RufPlatformProfile.lowPower,
                label: l10n.power_platform_profile_low_power,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.select((AsusFanBloc bloc) => bloc.state);
    final bloc = context.read<AsusFanBloc>();
    return ContainerRufcc(
      child: Row(
        children: [
          Checkbox(
            value: state.isMultiFanViewMode,
            onChanged: (value) {
              bloc.add(
                AsusFanEventSetMultiFanViewMode(isMultiFanViewMode: value!),
              );
            },
          ),
          Text(l10n.fan_curve_checkbox_multi_view),
          const Spacer(),
          SizedBox(
            height: 42,
            width: 225,
            child: FilledButton(
              onPressed: () {
                bloc.add(AsusFanEventResetCurvesDefault());
              },
              child: Text(l10n.fan_curve_button_factory_defaults),
            ),
          ),
        ],
      ),
    );
  }
}

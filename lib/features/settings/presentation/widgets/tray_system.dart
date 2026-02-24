import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/settings/presentation/cubit/systray_cubit.dart';
import 'package:rufcc/features/settings/presentation/cubit/systray_state.dart';
import 'package:rufcc/l10n/app_localizations.dart';

class TraySystemSettings extends StatelessWidget {
  const TraySystemSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SystrayCubit, SystrayState>(
      builder: (context, state) {
        return Row(
          children: [
            SelectableText(
              AppLocalizations.of(context)!.app_setting_systray_label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (!state.isSupported) const SizedBox(width: 8),
            if (!state.isSupported)
              SelectableText(
                '(${AppLocalizations.of(context)!.not_supported})',
                style: const TextStyle(color: Colors.grey),
              ),
            const Spacer(),
            Switch(
              value: state.isEnabled && state.isSupported,
              onChanged: (value) {
                if (state.isSupported) {
                  context.read<SystrayCubit>().setEnabled(value);
                }
              },
            ),
          ],
        );
      },
    );
  }
}

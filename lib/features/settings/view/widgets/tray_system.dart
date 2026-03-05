import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/systray/cubit/systray_cubit.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';

class TraySystemSettings extends StatelessWidget {
  const TraySystemSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SystrayCubit>().state;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SelectableText(
                    AppLocalizations.of(context)!.settings_systray_label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (!state.isSupported) const SizedBox(width: 8),
                  if (!state.isSupported)
                    SelectableText(
                      '(${AppLocalizations.of(context)!.settings_not_supported_label})',
                      style: const TextStyle(color: Colors.grey),
                    ),
                ],
              ),
              Text(
                AppLocalizations.of(context)!.settings_systray_desc,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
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
  }
}

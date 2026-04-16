import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/features/system/cubit/system_cubit.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class RequirementsWidget extends StatelessWidget {
  const RequirementsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final systemInfo = context.watch<SystemCubit>().state;
    final l10n = AppLocalizations.of(context)!;
    final textTheme = theme.textTheme;

    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          l10n.about_requirements_title,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),

        ContainerRufcc(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (systemInfo.vendor.oem == OEM.asus)
                Row(
                  children: [
                    Checkbox(
                      isError: true,
                      tristate: true,
                      checkColor: theme.colorScheme.primary,
                      fillColor: WidgetStateProperty.all(
                        theme.colorScheme.primaryContainer,
                      ),
                      value: systemInfo.oemStatus.asusStatus?.isAsusdEnabled,
                      onChanged: null,
                    ),
                    Tooltip(
                      preferBelow: false,
                      message: l10n.about_requirements_asusd_tooltip(
                        systemInfo.vendor.serie,
                      ),
                      child: const SelectableText('Asusd'),
                    ),
                  ],
                ),
              if (systemInfo.vendor.oem == OEM.asus)
                Row(
                  children: [
                    Checkbox(
                      isError: true,
                      tristate: true,
                      checkColor: theme.colorScheme.primary,
                      fillColor: WidgetStateProperty.all(
                        theme.colorScheme.primaryContainer,
                      ),
                      value: systemInfo.oemStatus.asusStatus?.interfaces
                          .contains(AsusdInterfacesNames.asusArmoury),
                      onChanged: null,
                    ),
                    Tooltip(
                      preferBelow: false,
                      message: l10n.about_requirements_asuswmi_tooltip,
                      child: const SelectableText('Asus-wmi'),
                    ),
                  ],
                ),
              Row(
                children: [
                  Checkbox(
                    isError: true,
                    tristate: true,
                    checkColor: theme.colorScheme.primary,
                    fillColor: WidgetStateProperty.all(
                      theme.colorScheme.primaryContainer,
                    ),
                    value:
                        systemInfo.osInfo.sessionType.toLowerCase() ==
                        'wayland',
                    onChanged: null,
                  ),
                  Tooltip(
                    preferBelow: false,
                    message: l10n.about_requirements_wayland_tooltip,
                    child: const SelectableText('Wayland'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

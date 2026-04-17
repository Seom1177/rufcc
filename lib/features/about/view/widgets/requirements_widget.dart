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
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 8,
                children: [
                  _RequirementIndicator(
                    isSupported:
                        systemInfo.osInfo.sessionType.toLowerCase() ==
                        'wayland',
                  ),
                  Tooltip(
                    preferBelow: false,
                    message: l10n.about_requirements_wayland_tooltip,
                    child: const SelectableText('Wayland'),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  _RequirementIndicator(
                    isOptional: true,
                    isSupported: systemInfo.backendStatus.cardwireSupport,
                  ),
                  Tooltip(
                    preferBelow: false,
                    message: l10n.about_requirements_cardwire_tooltip,
                    child: const SelectableText('Cardwire'),
                  ),
                ],
              ),
              if (systemInfo.vendor.oem == OEM.asus)
                Row(
                  spacing: 8,
                  children: [
                    _RequirementIndicator(
                      isSupported:
                          systemInfo.backendStatus.asusStatus?.isAsusdEnabled ??
                          false,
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
                  spacing: 8,
                  children: [
                    _RequirementIndicator(
                      isSupported:
                          systemInfo.backendStatus.asusStatus?.interfaces
                              .contains(AsusdInterfacesNames.asusArmoury) ??
                          false,
                    ),
                    Tooltip(
                      preferBelow: false,
                      message: l10n.about_requirements_asuswmi_tooltip,
                      child: const SelectableText('Linux >= 6.19 (Asus-wmi)'),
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

class _RequirementIndicator extends StatelessWidget {
  const _RequirementIndicator({
    required this.isSupported,
    this.isOptional = false,
  });
  final bool isSupported;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    late final Color colorIndicator;
    if (isSupported) {
      colorIndicator = Colors.green;
    } else {
      colorIndicator = isOptional ? Colors.amber : Colors.red;
    }
    return CircleAvatar(radius: 4, backgroundColor: colorIndicator);
  }
}

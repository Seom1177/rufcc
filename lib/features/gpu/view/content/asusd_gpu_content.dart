import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';
import 'package:rufcc/features/gpu/view/widgets/gpu_switcher_widget.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class AsusdGpuContent extends StatelessWidget {
  const AsusdGpuContent({super.key});

  @override
  Widget build(BuildContext context) {
    final asusd = context.select(
      (GpuCubit cubit) => cubit.state.asusdGraphicsState,
    );
    final l10n = AppLocalizations.of(context)!;

    return Expanded(
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.gpu_mode_asusd_hybrid_warning,
          ),
          GpuSwitcherWidget(
            selectedGpuMode: asusd.gpuMode,
            queuedGpuMode: asusd.queuedGpuValue,
            onSelected: (mode) {
              context.read<GpuCubit>().setAsusdGpuMode(mode);
            },
            availableGpuModes: [
              GpuItem(
                name: l10n.gpu_mode_ultimate_name,
                description: l10n.gpu_mode_ultimate_description,
                icon: LucideIcons.rocket,
                value: GpuMode.ultimate,
              ),
              GpuItem(
                name: l10n.gpu_mode_hybrid_name,
                description: l10n.gpu_mode_hybrid_description,
                icon: LucideIcons.bolt,
                value: GpuMode.hybrid,
              ),
              GpuItem(
                name: l10n.gpu_mode_integrated_name,
                description: l10n.gpu_mode_integrated_description,
                icon: LucideIcons.leaf,
                value: GpuMode.integrated,
              ),
            ],
          ),
          if (asusd.queuedGpuValue != GpuMode.unknown)
            SelectableText.rich(
              TextSpan(
                text: l10n.gpu_mode_note,
                style: const TextStyle(fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: l10n.gpu_mode_restart_note,
                    style: const TextStyle(fontWeight: FontWeight.normal),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';
import 'package:rufcc/features/gpu/view/widgets/gpu_switcher_widget.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class CardwireGpuContent extends StatelessWidget {
  const CardwireGpuContent({super.key});

  @override
  Widget build(BuildContext context) {
    final cardwire = context.select(
      (GpuCubit cubit) => cubit.state.cardwireGraphicsState,
    );
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text('Cardwire'),
        GpuSwitcherWidget(
          selectedGpuMode: cardwire.gpuMode,
          onSelected: (mode) {
            context.read<GpuCubit>().setAsusdGpuMode(mode);
          },
          availableGpuModes: [
            GpuItem(
              name: 'Manual',
              description: 'Manual mode',
              icon: LucideIcons.notebookPen,
              value: GpuMode.manual,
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
      ],
    );
  }
}

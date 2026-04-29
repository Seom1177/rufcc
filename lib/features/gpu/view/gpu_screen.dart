import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/core/widgets/snackbar_rufcc.dart';
import 'package:rufcc/features/gpu/cubit/extensions/gpu_message_extension.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';
import 'package:rufcc/features/gpu/view/content/asusd_gpu_content.dart';
import 'package:rufcc/features/gpu/view/content/cardwire_gpu_content.dart';

class GpuScreen extends StatelessWidget {
  const GpuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GpuCubit(),
      child: BlocListener<GpuCubit, GpuRouterState>(
        listener: (context, state) {
          final message = state.getLocalizedMessage(context);
          if (message != null) {
            final lastOp = state.backendSelected == GpuBackend.asusd
                ? state.asusdGraphicsState.lastOperation
                : state.cardwireGraphicsState.lastOperation;

            showSnackBarRufcc(
              context: context,
              status: lastOp.status,
              message: message,
            );
          }
        },
        child: const _GpuContent(),
      ),
    );
  }
}

class _GpuContent extends StatelessWidget {
  const _GpuContent();

  @override
  Widget build(BuildContext context) {
    final backends = context.select((GpuCubit cubit) => cubit.state.backends);
    final backendSelected = context.select(
      (GpuCubit cubit) => cubit.state.backendSelected,
    );
    final l10n = AppLocalizations.of(context)!;

    return Column(
      spacing: 16,
      children: [
        if (backends.length > 1)
          ContainerRufcc(
            child: Row(
              children: [
                SelectableText(
                  l10n.gpu_select_backend,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                StyledDropdownMenu(
                  leadingIcon: backendSelected == GpuBackend.asusd
                      ? const Icon(LucideIcons.cpu)
                      : const Icon(LucideIcons.gpu),
                  onSelected: (value) {
                    if (value != null) {
                      context.read<GpuCubit>().changeBackend(value);
                    }
                  },
                  initialSelection: backendSelected,
                  dropdownMenuEntries: [
                    if (backends.contains(GpuBackend.asusd))
                      const DropdownMenuEntry(
                        value: GpuBackend.asusd,
                        label: 'Asusd',
                        leadingIcon: Icon(LucideIcons.cpu),
                      ),
                    if (backends.contains(GpuBackend.cardwire))
                      const DropdownMenuEntry(
                        value: GpuBackend.cardwire,
                        label: 'Cardwire',
                        leadingIcon: Icon(LucideIcons.gpu),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (backends.isNotEmpty) const _BackendGpuRouterContent(),
      ],
    );
  }
}

class _BackendGpuRouterContent extends StatelessWidget {
  const _BackendGpuRouterContent();

  @override
  Widget build(BuildContext context) {
    final backendSelected = context.select(
      (GpuCubit cubit) => cubit.state.backendSelected,
    );
    return switch (backendSelected) {
      GpuBackend.asusd => const AsusdGpuContent(),
      GpuBackend.cardwire => const CardwireGpuContent(),
      // _ => SizedBox.shrink(),
    };
  }
}

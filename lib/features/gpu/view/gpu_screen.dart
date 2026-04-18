import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';

class GpuScreen extends StatelessWidget {
  const GpuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GpuCubit(),
      child: BlocListener<GpuCubit, GpuRouterState>(
        listener: (context, state) {},
        child: const _GpuContent(),
      ),
    );
  }
}

class _GpuContent extends StatelessWidget {
  const _GpuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Coming soon...'));
  }
}

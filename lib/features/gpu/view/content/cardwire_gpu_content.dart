import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';

class CardwireGpuContent extends StatelessWidget {
  const CardwireGpuContent({super.key});

  @override
  Widget build(BuildContext context) {
    final cardwire = context.select(
      (GpuCubit cubit) => cubit.state.cardwireGraphicsState,
    );
    return Container(child: null);
  }
}

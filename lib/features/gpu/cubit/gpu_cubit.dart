import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

part 'gpu_state.dart';

class GpuCubit extends HydratedCubit<GpuRouterState> {
  GpuCubit() : super(const GpuRouterState()) {
    _systemInfoSubscription = SystemInfoSignal.rustSignalStream.listen((
      signal,
    ) {
      final info = signal.message;
      final backends = <GpuBackend>[];
      if (info.backendStatus.asusStatus.isAsusdEnabled) {
        _initAsusdGraphicsSubscription();
        backends.add(GpuBackend.asusd);
      }
      if (info.backendStatus.isCardwiredEnabled) {
        _initCardwireGraphicsSubscription();
        backends.add(GpuBackend.cardwire);
      }
      emit(
        state.copyWith(
          backends: backends,
          backendSelected: backends.contains(state.backendSelected)
              ? null // don't change selected backend (hydratatedcubit)
              : backends.first,
        ),
      );
    });
  }

  void _initAsusdGraphicsSubscription() {
    _asusdGraphicsSubscription = AsusdGraphicsSignal.rustSignalStream.listen((
      signal,
    ) {
      final asusd = signal.message;
      emit(
        state.copyWith(
          asusdGraphicsState: state.asusdGraphicsState.copyWith(
            gpuMode: asusd.gpuModeBios,
            lastOperation: asusd.lastOperation,
            queuedGpuValue: asusd.queuedGpuValue,
          ),
        ),
      );
    });
  }

  void _initCardwireGraphicsSubscription() {}

  StreamSubscription? _systemInfoSubscription;
  StreamSubscription? _asusdGraphicsSubscription;
  StreamSubscription? _cardwireGraphicsSubscription;

  @override
  Future<void> close() {
    _systemInfoSubscription?.cancel();
    _asusdGraphicsSubscription?.cancel();
    _cardwireGraphicsSubscription?.cancel();
    return super.close();
  }

  @override
  GpuRouterState? fromJson(Map<String, dynamic> json) {
    return state.copyWith(
      backendSelected: GpuBackend.values[json['gpu_router_backend_selected']],
    );
  }

  @override
  Map<String, dynamic>? toJson(GpuRouterState state) {
    return {'gpu_router_backend_selected': state.backendSelected.index};
  }
}

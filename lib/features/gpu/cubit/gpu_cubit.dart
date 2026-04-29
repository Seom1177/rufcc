import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

part 'gpu_state.dart';

class GpuCubit extends HydratedCubit<GpuRouterState> {
  GpuCubit() : super(const GpuRouterState()) {
    // ---------------------------------------------------------------------------
    // Lifecycle
    // ---------------------------------------------------------------------------

    /// Use last signal
    final info = SystemInfoSignal.latestRustSignal?.message;
    final backends = <GpuBackend>[];
    if (info != null) {
      if (info.backendStatus.asusStatus.isAsusdEnabled) {
        _initAsusdGraphicsSubscription();
        backends.add(GpuBackend.asusd);
      }
      if (info.backendStatus.isCardwiredEnabled) {
        _initCardwireGraphicsSubscription();
        backends.add(GpuBackend.cardwire);
      }
    }

    emit(
      state.copyWith(
        backends: backends,
        backendSelected: backends.contains(state.backendSelected)
            ? null // don't change selected backend (hydratatedcubit)
            : backends.first,
      ),
    );

    /// Initialize the cubit.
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

  /// Listen to asusd graphics changes.
  void _initAsusdGraphicsSubscription() {
    const AsusdGraphicsGetMode().sendSignalToRust();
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

  /// Listen to cardwire graphics changes.
  void _initCardwireGraphicsSubscription() {}

  StreamSubscription? _systemInfoSubscription;
  StreamSubscription? _asusdGraphicsSubscription;
  StreamSubscription? _cardwireGraphicsSubscription;

  /// Change backend.
  void changeBackend(GpuBackend backend) {
    emit(state.copyWith(backendSelected: backend));
  }

  /// Change asusd gpu mode.
  void setAsusdGpuMode(GpuMode mode) {
    switch (state.backendSelected) {
      case GpuBackend.asusd:
        AsusdGraphicsSetMode(gpuModeBios: mode).sendSignalToRust();
        break;
      case GpuBackend.cardwire:
        break;
    }
  }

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

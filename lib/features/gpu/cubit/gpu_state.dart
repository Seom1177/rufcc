part of 'gpu_cubit.dart';

enum GpuBackend { asusd, cardwire }

class GpuRouterState extends Equatable {
  const GpuRouterState({
    this.backendSelected = GpuBackend.asusd,
    this.backends = const [],
    this.asusdGraphicsState = const AsusdGraphicsState(),
    this.cardwireGraphicsState = const CardwireGraphicsState(),
  });
  final GpuBackend backendSelected;
  final List<GpuBackend> backends;
  final AsusdGraphicsState asusdGraphicsState;
  final CardwireGraphicsState cardwireGraphicsState;

  GpuRouterState copyWith({
    GpuBackend? backendSelected,
    List<GpuBackend>? backends,
    AsusdGraphicsState? asusdGraphicsState,
    CardwireGraphicsState? cardwireGraphicsState,
  }) {
    return GpuRouterState(
      backendSelected: backendSelected ?? this.backendSelected,
      backends: backends ?? this.backends,
      asusdGraphicsState: asusdGraphicsState ?? this.asusdGraphicsState,
      cardwireGraphicsState:
          cardwireGraphicsState ?? this.cardwireGraphicsState,
    );
  }

  @override
  List<Object> get props => [
    backendSelected,
    backends,
    asusdGraphicsState,
    cardwireGraphicsState,
  ];
}

class AsusdGraphicsState extends Equatable {
  const AsusdGraphicsState({
    this.gpuMode = GpuMode.error,
    this.queuedGpuValue = GpuMode.error,
    this.lastOperation = const GraphicsResult(
      operation: GraphicsOperation.init,
      status: StatusOperationPiece.success,
    ),
  });
  final GpuMode gpuMode;
  final GpuMode queuedGpuValue;
  final GraphicsResult lastOperation;

  AsusdGraphicsState copyWith({
    GpuMode? gpuMode,
    GpuMode? queuedGpuValue,
    GraphicsResult? lastOperation,
  }) {
    return AsusdGraphicsState(
      gpuMode: gpuMode ?? this.gpuMode,
      queuedGpuValue: queuedGpuValue ?? this.queuedGpuValue,
      lastOperation: lastOperation ?? this.lastOperation,
    );
  }

  @override
  List<Object> get props => [gpuMode, queuedGpuValue, lastOperation];
}

class CardwireGraphicsState extends Equatable {
  const CardwireGraphicsState({
    this.gpuMode = GpuMode.error,
    this.lastOperation = const GraphicsResult(
      operation: GraphicsOperation.init,
      status: StatusOperationPiece.success,
    ),
  });
  final GpuMode gpuMode;
  final GraphicsResult lastOperation;

  CardwireGraphicsState copyWith({
    GpuMode? gpuMode,
    bool? queuedGpuValue,
    GraphicsResult? lastOperation,
  }) {
    return CardwireGraphicsState(
      gpuMode: gpuMode ?? this.gpuMode,
      lastOperation: lastOperation ?? this.lastOperation,
    );
  }

  @override
  List<Object> get props => [gpuMode, lastOperation];
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:stream_transform/stream_transform.dart';

part 'asus_fan_event.dart';
part 'asus_fan_state.dart';

class AsusFanBloc extends HydratedBloc<AsusFanEvent, AsusFanState> {
  AsusFanBloc() : super(const AsusFanState()) {
    // ---------------------------------------------------------------------------
    // Events
    // ---------------------------------------------------------------------------

    on<_AsusFanEventSubscriptionUpdated>(_onSubscriptionUpdated);
    on<AsusFanEventGetCurves>(_getCurves);
    on<AsusFanEventResetCurvesDefault>(_resetFanCurvesDefaultAsus);
    on<AsusFanEventSetProfile>(_setProfile);
    on<AsusFanEventSetCurve>(
      _setCurve,
      transformer: (events, mapper) =>
          events.debounce(const Duration(seconds: 3)).switchMap(mapper),
    );
    on<AsusFanEventSetCurveToAll>(
      _setCurveToAll,
      transformer: (events, mapper) =>
          events.debounce(const Duration(seconds: 3)).switchMap(mapper),
    );
    on<AsusFanEventSetMultiFanViewMode>(_setViewMode);
    on<AsusFanEventSetSelectedFan>(_setSelectedFan);

    // ---------------------------------------------------------------------------
    // Lifecycle
    // ---------------------------------------------------------------------------

    // Initialize the state with the latest fan curves from Rust if available
    add(AsusFanEventGetCurves());

    // Listen to fan curves from Rust
    _fanCurvesSubscription = AsusFanCurvesSignal.rustSignalStream.listen((
      signal,
    ) {
      final message = signal.message;
      final curves = message.fansCurves;
      AsusFanSelected? selectedFan;

      final fanCurveCpu = curves?.cast<CurveDataPiece?>().firstWhere(
        (e) => e?.fan == FanCurvePUEnumPiece.cpu,
        orElse: () => null,
      );
      final fanCurveGpu = curves?.cast<CurveDataPiece?>().firstWhere(
        (e) => e?.fan == FanCurvePUEnumPiece.gpu,
        orElse: () => null,
      );
      final fanCurveMid = curves?.cast<CurveDataPiece?>().firstWhere(
        (e) => e?.fan == FanCurvePUEnumPiece.mid,
        orElse: () => null,
      );

      // avoid invalid states
      if ((state.selectedFan == AsusFanSelected.cpu && fanCurveCpu == null) ||
          (state.selectedFan == AsusFanSelected.gpu && fanCurveGpu == null) ||
          (state.selectedFan == AsusFanSelected.mid && fanCurveMid == null)) {
        selectedFan = AsusFanSelected.all;
      }

      add(
        _AsusFanEventSubscriptionUpdated(
          lastOperation: message.lastOperation,
          selectedFan: selectedFan,
          profile: message.profile,
          fanCurveCpu: fanCurveCpu,
          fanCurveGpu: fanCurveGpu,
          fanCurveMid: fanCurveMid,
        ),
      );
    });
  }

  /// Requests fan curves from Rust for a specific platform profile.
  void _getCurves(AsusFanEventGetCurves event, Emitter<AsusFanState> emit) {
    AsusFanGetCurves(profile: state.profile).sendSignalToRust();
  }

  /// Resets all fan curves to their factory defaults for the current profile.
  void _resetFanCurvesDefaultAsus(
    AsusFanEventResetCurvesDefault event,
    Emitter<AsusFanState> emit,
  ) {
    const AsusFanResetCurvesDefault().sendSignalToRust();
  }

  /// Sets the platform profile for the fan curves.
  void _setProfile(AsusFanEventSetProfile event, Emitter<AsusFanState> emit) {
    AsusFanGetCurves(profile: event.profile).sendSignalToRust();
  }

  /// Sets the view mode for the fan curves.
  void _setViewMode(
    AsusFanEventSetMultiFanViewMode event,
    Emitter<AsusFanState> emit,
  ) {
    emit(state.copyWith(isMultiFanViewMode: event.isMultiFanViewMode));
  }

  /// Sets the selected fan for the fan curves.
  void _setSelectedFan(
    AsusFanEventSetSelectedFan event,
    Emitter<AsusFanState> emit,
  ) {
    emit(state.copyWith(selectedFan: event.selectedFan));
  }

  /// Updates a specific fan curve in the Rust backend.
  void _setCurve(AsusFanEventSetCurve event, Emitter<AsusFanState> emit) {
    AsusFanSetCurve(curveData: event.curveData).sendSignalToRust();
  }

  /// Updates all fan curves in the Rust backend.
  void _setCurveToAll(
    AsusFanEventSetCurveToAll event,
    Emitter<AsusFanState> emit,
  ) {
    AsusFanSetCurveToAll(
      enabled: event.enabled,
      pwm: event.pwm,
      temp: event.temp,
    ).sendSignalToRust();
  }

  /// Handles updates from the Rust backend.
  ///
  /// This method is called when the `FanCurvesAsusSignal` emits a new value.
  /// It updates the state with the new fan curve data.
  StreamSubscription? _fanCurvesSubscription;

  void _onSubscriptionUpdated(
    _AsusFanEventSubscriptionUpdated event,
    Emitter<AsusFanState> emit,
  ) {
    emit(
      state.copyWith(
        lastOperation: event.lastOperation,
        selectedFan: event.selectedFan,
        profile: event.profile,
        fanCurveCpu: event.fanCurveCpu,
        fanCurveGpu: event.fanCurveGpu,
        fanCurveMid: event.fanCurveMid,
      ),
    );
  }

  @override
  Future<void> close() {
    _fanCurvesSubscription?.cancel();
    return super.close();
  }

  @override
  AsusFanState? fromJson(Map<String, dynamic> json) {
    final profile =
        RufPlatformProfile.values[json['asus_fan_profile'] as int? ??
            RufPlatformProfile.balanced.index];
    final isMultiFanViewMode =
        json['asus_fan_isMultiFanViewMode'] as bool? ?? true;
    final selectedFan =
        AsusFanSelected.values[json['asus_fan_selectedFan'] as int? ??
            AsusFanSelected.cpu.index];
    return state.copyWith(
      profile: profile,
      isMultiFanViewMode: isMultiFanViewMode,
      selectedFan: selectedFan,
    );
  }

  @override
  Map<String, dynamic>? toJson(AsusFanState state) {
    return {
      'asus_fan_profile': state.profile.index,
      'asus_fan_isMultiFanViewMode': state.isMultiFanViewMode,
      'asus_fan_selectedFan': state.selectedFan.index,
    };
  }
}

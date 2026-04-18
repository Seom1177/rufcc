import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

part 'system_state.dart';

class SystemCubit extends Cubit<SystemState> {
  SystemCubit() : super(const SystemState()) {
    _systemInfoSubscription = SystemInfoSignal.rustSignalStream.listen((
      signal,
    ) {
      final info = signal.message;
      emit(
        state.copyWith(
          vendor: info.vendor,
          osInfo: info.osInfo,
          backendStatus: state.backendStatus.copyWith(
            cardwireSupport: info.backendStatus.isCardwiredEnabled,
            asusStatus: info.backendStatus.asusStatus,
          ),
        ),
      );
    });
  }

  StreamSubscription? _systemInfoSubscription;

  @override
  Future<void> close() {
    _systemInfoSubscription?.cancel();
    return super.close();
  }
}

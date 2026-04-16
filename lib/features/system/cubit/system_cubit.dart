import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

part 'system_state.dart';

class SystemCubit extends Cubit<SystemState> {
  SystemCubit() : super(const SystemState()) {
    SystemInfoSignal.rustSignalStream.listen((signal) {
      final info = signal.message;
      emit(state.copyWith(vendor: info.vendor, osInfo: info.osInfo));
    });
    AsusStatusSignal.rustSignalStream.listen((signal) {
      final info = signal.message;
      emit(
        state.copyWith(
          oemStatus: OemStatus(
            asusStatus: AsusStatus(
              isAsusdEnabled: info.isAsusdEnabled,
              interfaces: info.interfaces,
            ),
          ),
        ),
      );
    });
  }
}

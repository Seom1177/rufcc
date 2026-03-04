import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:rufcc/features/systray/cubit/systray_state.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/core/services/window_header_service.dart';

class SystrayCubit extends HydratedCubit<SystrayState> {
  SystrayCubit({required WindowHeaderService windowHeaderService})
    : _windowHeaderService = windowHeaderService,
      super(const SystrayState()) {
    _init();
  }

  final WindowHeaderService _windowHeaderService;

  StreamSubscription? _rustSub;
  StreamSubscription? _rustActionSub;
  AppLocalizations? _l10n;

  void _init() {
    _rustSub = SystraySignal.rustSignalStream.listen((signal) {
      final msg = signal.message;
      emit(state.copyWith(isSupported: msg.isSupported));

      final active = msg.isSupported && state.isEnabled;
      _windowHeaderService.setSystrayActive(active);
    });

    _rustActionSub = TrayActionSignal.rustSignalStream.listen((signal) {
      final action = signal.message.action;
      if (action == TrayAction.show) {
        _windowHeaderService.showWindow();
      } else if (action == TrayAction.exit) {
        exit(0);
      }
    });

    final latest = SystraySignal.latestRustSignal;
    if (latest != null) {
      final msg = latest.message;
      emit(state.copyWith(isSupported: msg.isSupported));

      final active = msg.isSupported && state.isEnabled;
      _windowHeaderService.setSystrayActive(active);
    }

    // Sync state with Rust if enabled after hydration
    if (state.isEnabled) {
      _sendStateToRust(true);
    }
  }

  void updateLanguage(String? languageCode) {
    final locale = languageCode != null
        ? ui.Locale(languageCode)
        : ui.PlatformDispatcher.instance.locale;

    _l10n = lookupAppLocalizations(locale);

    if (state.isEnabled) {
      _sendStateToRust(true);
    }
  }

  void _sendStateToRust(bool enabled) {
    SetSystray(
      enabled: enabled,
      titleShow: _l10n?.tray_show ?? 'Show',
      titleExit: _l10n?.tray_exit ?? 'Exit',
    ).sendSignalToRust();
  }

  void setEnabled(bool enabled) {
    emit(state.copyWith(isEnabled: enabled));
    _sendStateToRust(enabled);
  }

  @override
  SystrayState? fromJson(Map<String, dynamic> json) {
    return SystrayState(isEnabled: json['systray_isEnabled'] as bool? ?? false);
  }

  @override
  Map<String, dynamic>? toJson(SystrayState state) {
    return {'systray_isEnabled': state.isEnabled};
  }

  @override
  Future<void> close() {
    _rustSub?.cancel();
    _rustActionSub?.cancel();
    return super.close();
  }
}

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rufcc/features/systray/cubit/systray_state.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/core/services/window_header_service.dart';

class SystrayCubit extends Cubit<SystrayState> {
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
    _rustSub = SystrayStateSignal.rustSignalStream.listen((signal) {
      final msg = signal.message;
      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _windowHeaderService.setSystrayActive(active);
    });

    _rustActionSub = TrayActionSignal.rustSignalStream.listen((signal) {
      final action = signal.message.action;
      if (action == 'show') {
        _windowHeaderService.showWindow();
      } else if (action == 'exit') {
        exit(0);
      }
    });

    final latest = SystrayStateSignal.latestRustSignal;
    if (latest != null) {
      final msg = latest.message;
      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _windowHeaderService.setSystrayActive(active);
    }

    _getSystrayEnabled().then((enabled) {
      setEnabled(enabled);
    });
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
    SetKnsiActive(
      enabled: enabled,
      titleShow: _l10n?.tray_show ?? 'Show',
      titleExit: _l10n?.tray_exit ?? 'Exit',
    ).sendSignalToRust();
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = SharedPreferencesAsync();
    emit(state.copyWith(isEnabled: enabled));
    await prefs.setBool('systray_enabled', enabled);
    _sendStateToRust(enabled);
  }

  Future<bool> _getSystrayEnabled() async {
    final prefs = SharedPreferencesAsync();
    final sys = await prefs.getBool('systray_enabled');
    return sys ??
        SystrayStateSignal.latestRustSignal?.message.isEnabled ??
        false;
  }

  @override
  Future<void> close() {
    _rustSub?.cancel();
    _rustActionSub?.cancel();
    return super.close();
  }
}

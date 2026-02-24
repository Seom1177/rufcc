import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rufcc/core/settings/cubit/settings_cubit.dart';
import 'package:rufcc/core/systray/cubit/systray_state.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/core/systray/services/platform_service.dart';

class SystrayCubit extends Cubit<SystrayState> {
  SystrayCubit({
    required SettingsCubit settingsCubit,
    required PlatformService platformService,
  }) : _settingsCubit = settingsCubit,
       _platformService = platformService,
       super(const SystrayState()) {
    _init();
  }

  final SettingsCubit _settingsCubit;
  final PlatformService _platformService;

  StreamSubscription? _settingsSub;
  StreamSubscription? _rustSub;
  StreamSubscription? _rustActionSub;
  AppLocalizations? _l10n;

  void _init() {
    _settingsSub = _settingsCubit.stream.listen((settings) {
      _updateTranslations(settings.language);
    });

    _rustSub = SystrayStateSignal.rustSignalStream.listen((signal) {
      final msg = signal.message;
      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _platformService.setSystrayActive(active);
    });

    _rustActionSub = TrayActionSignal.rustSignalStream.listen((signal) {
      final action = signal.message.action;
      if (action == 'show') {
        _platformService.showWindow();
      } else if (action == 'exit') {
        exit(0);
      }
    });

    _updateTranslations(_settingsCubit.state.language);

    final latest = SystrayStateSignal.latestRustSignal;
    if (latest != null) {
      final msg = latest.message;
      emit(
        state.copyWith(isSupported: msg.isSupported, isEnabled: msg.isEnabled),
      );

      final active = msg.isSupported && msg.isEnabled;
      _platformService.setSystrayActive(active);
    }

    _getSystrayEnabled().then((enabled) {
      setEnabled(enabled);
    });
  }

  void _updateTranslations(String? languageCode) {
    final locale = languageCode != null
        ? Locale(languageCode)
        : _platformService.getCurrentLocale();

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
    _settingsSub?.cancel();
    _rustSub?.cancel();
    _rustActionSub?.cancel();
    return super.close();
  }
}

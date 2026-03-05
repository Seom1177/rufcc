import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

part 'asus_platform_state.dart';

class AsusPlatformCubit extends Cubit<AsusPlatformState> {
  AsusPlatformCubit() : super(const AsusPlatformState()) {
    // ---------------------------------------------------------------------------
    // Lifecycle
    // ---------------------------------------------------------------------------

    /// Initialize the cubit.
    emit(
      state.copyWith(
        isThrottlePolicySupported:
            AsusPlatformThrottlePolicySignal.latestRustSignal?.message != null,
        isChargeLimitSupported:
            AsusPlatformChargeLimitSignal.latestRustSignal?.message != null,
        chargeLimit: AsusPlatformChargeLimitSignal.latestRustSignal?.message,
        eppPolicy: AsusPlatformEppPolicySignal.latestRustSignal?.message,
        platformProfile: AsusPlatformSignal.latestRustSignal?.message,
        throttlePolicy:
            AsusPlatformThrottlePolicySignal.latestRustSignal?.message,
      ),
    );

    /// Listen to charge limit changes.
    _chargeLimitSubscription = AsusPlatformChargeLimitSignal.rustSignalStream
        .listen((signal) {
          bool? supported;
          if (!state.isChargeLimitSupported) {
            supported = true;
          }
          emit(
            state.copyWith(
              isChargeLimitSupported: supported,
              chargeLimit: signal.message,
            ),
          );
        });

    /// Listen to EPP policy changes.
    _eppPolicySubscription = AsusPlatformEppPolicySignal.rustSignalStream
        .listen((signal) {
          bool? supported;
          if (!state.isThrottlePolicySupported) {
            supported = true;
          }
          emit(
            state.copyWith(
              isThrottlePolicySupported: supported,
              eppPolicy: signal.message,
            ),
          );
        });

    /// Listen to platform profile changes.
    _platformProfileSubscription = AsusPlatformSignal.rustSignalStream.listen((
      signal,
    ) {
      bool? supported;
      if (!state.isThrottlePolicySupported) {
        supported = true;
      }
      emit(
        state.copyWith(
          isThrottlePolicySupported: supported,
          platformProfile: signal.message,
        ),
      );
    });

    /// Listen to throttle policy changes.
    _throttlePolicySubscription = AsusPlatformThrottlePolicySignal
        .rustSignalStream
        .listen((signal) {
          bool? supported;
          if (!state.isThrottlePolicySupported) {
            supported = true;
          }
          emit(
            state.copyWith(
              isThrottlePolicySupported: supported,
              throttlePolicy: signal.message,
            ),
          );
        });

    /// Starts the periodic refresh timer for all supported features.
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (state.isChargeLimitSupported) {
        const GetAsusPlatformChargeLimit().sendSignalToRust();
      }

      if (state.isThrottlePolicySupported) {
        const GetAsusPlatformEppPolicy().sendSignalToRust();
        const GetAsusPlatformProfile().sendSignalToRust();
        const GetAsusPlatformThrottlePolicy().sendSignalToRust();
      }
    });
  }

  Timer? _refreshTimer;
  StreamSubscription? _chargeLimitSubscription;
  StreamSubscription? _eppPolicySubscription;
  StreamSubscription? _platformProfileSubscription;
  StreamSubscription? _throttlePolicySubscription;

  // ---------------------------------------------------------------------------
  // Charge Limit
  // ---------------------------------------------------------------------------

  void setChargeLimit(int chargeLimit) {
    SetAsusPlatformChargeLimit(chargeLimit: chargeLimit).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // Platform Profile
  // ---------------------------------------------------------------------------

  void setPlatformProfile(RufPlatformProfile profile) {
    SetAsusPlatformProfile(platformProfile: profile).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // Throttle Policy
  // ---------------------------------------------------------------------------

  void setThrottleAcEnabled(bool enable) {
    SetEnableACAsusPlatformThrottlePolicy(enable: enable).sendSignalToRust();
  }

  void setThrottleBatteryEnabled(bool enable) {
    SetEnableBatteryAsusPlatformThrottlePolicy(
      enable: enable,
    ).sendSignalToRust();
  }

  void setThrottleAcProfile(RufPlatformProfile profile) {
    SetACProfileAsusPlatformThrottlePolicy(profile: profile).sendSignalToRust();
  }

  void setThrottleBatteryProfile(RufPlatformProfile profile) {
    SetBatteryProfileAsusPlatformThrottlePolicy(
      profile: profile,
    ).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // EPP Policy
  // ---------------------------------------------------------------------------

  void setEppEnabled(bool isEnabled) {
    SetEnableAsusPlatformEppPolicy(isEnabled: isEnabled).sendSignalToRust();
  }

  void setEppPerformanceMode(RufCPUEPP mode) {
    SetPerformanceAsusPlatformEppPolicy(performance: mode).sendSignalToRust();
  }

  void setEppBalancedMode(RufCPUEPP mode) {
    SetBalancedAsusPlatformEppPolicy(balanced: mode).sendSignalToRust();
  }

  void setEppLowPowerMode(RufCPUEPP mode) {
    SetLowPowerAsusPlatformEppPolicy(lowPower: mode).sendSignalToRust();
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    _chargeLimitSubscription?.cancel();
    _eppPolicySubscription?.cancel();
    _platformProfileSubscription?.cancel();
    _throttlePolicySubscription?.cancel();
    return super.close();
  }
}

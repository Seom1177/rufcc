import 'dart:async';

import 'package:rufcc/core/config/contans.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

/// Unified service for all Asus platform power features.
///
/// Encapsulates all Rinf signal communication for:
/// - Charge limit
/// - Platform profile
/// - Throttle policy
/// - EPP policy
///
/// Uses a singleton pattern to maintain state and a single refresh timer.
class AsusPlatformService {
  AsusPlatformService._internal() {
    _startRefreshTimer();
  }
  factory AsusPlatformService() => _instance;
  static final AsusPlatformService _instance = AsusPlatformService._internal();

  Timer? _refreshTimer;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Starts the periodic refresh timer for all supported features.
  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: timerInterval),
      (_) => refreshAll(),
    );
  }

  /// Requests fresh data from Rust for every supported feature.
  void refreshAll() {
    if (isChargeLimitSupported) {
      const GetAsusPlatformChargeLimit().sendSignalToRust();
    }
    if (isThrottlePolicySupported) {
      const GetAsusPlatformProfile().sendSignalToRust();
      const GetAsusPlatformThrottlePolicy().sendSignalToRust();
      const GetAsusPlatformEppPolicy().sendSignalToRust();
    }
  }

  /// Call this when the screen is disposed to avoid unnecessary polling.
  void stopRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  /// Call this when the screen is shown again.
  void resumeRefreshTimer() {
    if (_refreshTimer == null || !_refreshTimer!.isActive) {
      _startRefreshTimer();
    }
  }

  // ---------------------------------------------------------------------------
  // Support detection (inferred from whether the actor sent a signal)
  // ---------------------------------------------------------------------------

  bool get isChargeLimitSupported =>
      AsusPlatformChargeLimitSignal.latestRustSignal != null;

  /// ThrottlePolicy property enables: profile, throttle, and EPP actors.
  bool get isThrottlePolicySupported =>
      AsusPlatformSignal.latestRustSignal != null;

  // ---------------------------------------------------------------------------
  // Charge Limit
  // ---------------------------------------------------------------------------

  Stream<AsusPlatformChargeLimitSignal> get chargeLimitStream =>
      AsusPlatformChargeLimitSignal.rustSignalStream.map((s) => s.message);

  AsusPlatformChargeLimitSignal? get latestChargeLimit =>
      AsusPlatformChargeLimitSignal.latestRustSignal?.message;

  void setChargeLimit(int chargeLimit) {
    SetAsusPlatformChargeLimit(chargeLimit: chargeLimit).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // Platform Profile
  // ---------------------------------------------------------------------------

  Stream<AsusPlatformSignal> get profileStream =>
      AsusPlatformSignal.rustSignalStream.map((s) => s.message);

  AsusPlatformSignal? get latestProfile =>
      AsusPlatformSignal.latestRustSignal?.message;

  void setPlatformProfile(RufPlatformProfile profile) {
    SetAsusPlatformProfile(platformProfile: profile).sendSignalToRust();
  }

  // ---------------------------------------------------------------------------
  // Throttle Policy
  // ---------------------------------------------------------------------------

  Stream<AsusPlatformThrottlePolicySignal> get throttlePolicyStream =>
      AsusPlatformThrottlePolicySignal.rustSignalStream.map((s) => s.message);

  AsusPlatformThrottlePolicySignal? get latestThrottlePolicy =>
      AsusPlatformThrottlePolicySignal.latestRustSignal?.message;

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

  Stream<AsusPlatformEppPolicySignal> get eppPolicyStream =>
      AsusPlatformEppPolicySignal.rustSignalStream.map((s) => s.message);

  AsusPlatformEppPolicySignal? get latestEppPolicy =>
      AsusPlatformEppPolicySignal.latestRustSignal?.message;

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
}

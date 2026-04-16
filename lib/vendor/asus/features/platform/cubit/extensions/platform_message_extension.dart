import 'package:flutter/widgets.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';

extension AsusPlatformMessage on AsusPlatformState {
  /// Note: It was a bad idea have multiple signals on one cubit, there was a lot of states to handle.
  /// Returns a localized message for the last operation performed.
  String? getLocalizedMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    switch (entityStatus) {
      case AsusPlatformEntityStatus.chargeLimit:
        if (chargeLimit == null) return null;
        final lastOp = chargeLimit!.lastOperation;
        if (lastOp.operation == AsusPlatformChargeLimitOperation.init ||
            (lastOp.operation == AsusPlatformChargeLimitOperation.get &&
                lastOp.status != StatusOperationPiece.success)) {
          return null;
        }

        if (lastOp.status == StatusOperationPiece.success) {
          return l10n.platform_charge_limit_set_success(
            chargeLimit!.currentChargeLimit ?? 0,
          );
        } else {
          return l10n.platform_charge_limit_set_error;
        }

      case AsusPlatformEntityStatus.eppPolicy:
        if (eppPolicy == null) return null;
        final lastOp = eppPolicy!.lastOperation;
        if (lastOp.operation == AsusPlatformEppPolicyOperation.init) {
          return null;
        }
        if (lastOp.operation == AsusPlatformEppPolicyOperation.get) {
          return null;
        }

        if (lastOp.status == StatusOperationPiece.success) {
          switch (lastOp.operation) {
            case AsusPlatformEppPolicyOperation.setEnable:
              return l10n.platform_epp_set_enable_success(
                _getStatusName(eppPolicy!.isEnabled ?? false, l10n),
              );
            case AsusPlatformEppPolicyOperation.setPerformance:
              return l10n.platform_epp_set_performance_success(
                _getEppModeName(
                  eppPolicy!.performance ?? RufCPUEPP.defaultCpu,
                  l10n,
                ),
              );
            case AsusPlatformEppPolicyOperation.setBalanced:
              return l10n.platform_epp_set_balanced_success(
                _getEppModeName(
                  eppPolicy!.balanced ?? RufCPUEPP.defaultCpu,
                  l10n,
                ),
              );
            case AsusPlatformEppPolicyOperation.setLowPower:
              return l10n.platform_epp_set_low_power_success(
                _getEppModeName(
                  eppPolicy!.lowPower ?? RufCPUEPP.defaultCpu,
                  l10n,
                ),
              );
            default:
              return null;
          }
        } else {
          return l10n.platform_epp_set_error;
        }

      case AsusPlatformEntityStatus.platformProfile:
        if (platformProfile == null) return null;
        final lastOp = platformProfile!.lastOperation;
        if (lastOp.operation == AsusPlatformOperation.init) {
          return null;
        }
        if (lastOp.operation == AsusPlatformOperation.get) {
          return null;
        }

        if (lastOp.status == StatusOperationPiece.success) {
          return l10n.platform_profile_set_success;
        } else {
          return l10n.platform_profile_set_error;
        }

      case AsusPlatformEntityStatus.throttlePolicy:
        if (throttlePolicy == null) return null;
        final lastOp = throttlePolicy!.lastOperation;
        if (lastOp.operation == AsusPlatformThrottlePolicyOperation.init) {
          return null;
        }
        if (lastOp.operation == AsusPlatformThrottlePolicyOperation.get) {
          return null;
        }

        if (lastOp.status == StatusOperationPiece.success) {
          switch (lastOp.operation) {
            case AsusPlatformThrottlePolicyOperation.setEnableAc:
              return l10n.platform_throttle_set_enable_ac_success(
                _getStatusName(throttlePolicy!.isAcEnabled ?? false, l10n),
              );
            case AsusPlatformThrottlePolicyOperation.setEnableBattery:
              return l10n.platform_throttle_set_enable_battery_success(
                _getStatusName(throttlePolicy!.isBatteryEnabled ?? false, l10n),
              );
            case AsusPlatformThrottlePolicyOperation.setAcProfile:
              return l10n.platform_throttle_set_ac_profile_success(
                _getProfileName(
                  throttlePolicy!.acProfile ?? RufPlatformProfile.balanced,
                  l10n,
                ),
              );
            case AsusPlatformThrottlePolicyOperation.setBatteryProfile:
              return l10n.platform_throttle_set_battery_profile_success(
                _getProfileName(
                  throttlePolicy!.batteryProfile ?? RufPlatformProfile.balanced,
                  l10n,
                ),
              );
            default:
              return null;
          }
        } else {
          return l10n.platform_throttle_set_error;
        }
    }
  }

  /// Returns the status of the last operation performed.
  StatusOperationPiece getStatus() {
    switch (entityStatus) {
      case AsusPlatformEntityStatus.chargeLimit:
        return chargeLimit?.lastOperation.status ?? StatusOperationPiece.error;
      case AsusPlatformEntityStatus.eppPolicy:
        return eppPolicy?.lastOperation.status ?? StatusOperationPiece.error;
      case AsusPlatformEntityStatus.platformProfile:
        return platformProfile?.lastOperation.status ??
            StatusOperationPiece.error;
      case AsusPlatformEntityStatus.throttlePolicy:
        return throttlePolicy?.lastOperation.status ??
            StatusOperationPiece.error;
    }
  }

  String _getProfileName(RufPlatformProfile profile, AppLocalizations l10n) {
    switch (profile) {
      case RufPlatformProfile.balanced:
        return l10n.power_platform_profile_balanced;
      case RufPlatformProfile.performance:
        return l10n.power_platform_profile_performance;
      case RufPlatformProfile.lowPower:
        return l10n.power_platform_profile_low_power;
      case RufPlatformProfile.custom:
        return l10n.power_platform_profile_custom;
    }
  }

  String _getEppModeName(RufCPUEPP mode, AppLocalizations l10n) {
    switch (mode) {
      case RufCPUEPP.defaultCpu:
        return l10n.power_epp_option_default;
      case RufCPUEPP.performance:
        return l10n.power_epp_option_performance;
      case RufCPUEPP.balancePerformance:
        return l10n.power_epp_option_balance_performance;
      case RufCPUEPP.balancePower:
        return l10n.power_epp_option_balance_power;
      case RufCPUEPP.power:
        return l10n.power_epp_option_power;
    }
  }

  String _getStatusName(bool enabled, AppLocalizations l10n) {
    return enabled
        ? l10n.platform_status_enabled
        : l10n.platform_status_disabled;
  }
}

part of 'asus_platform_cubit.dart';

enum AsusPlatformEntityStatus {
  chargeLimit,
  eppPolicy,
  platformProfile,
  throttlePolicy,
}

class AsusPlatformState extends Equatable {
  const AsusPlatformState({
    this.entityStatus = AsusPlatformEntityStatus.chargeLimit,
    this.isChargeLimitSupported = false,
    this.isThrottlePolicySupported = false,
    this.chargeLimit,
    this.eppPolicy,
    this.platformProfile,
    this.throttlePolicy,
  });

  // Notification
  final AsusPlatformEntityStatus entityStatus;

  // supported features
  final bool isChargeLimitSupported;
  final bool isThrottlePolicySupported;

  // charge limit
  final AsusPlatformChargeLimitSignal? chargeLimit;

  // epp_policy
  final AsusPlatformEppPolicySignal? eppPolicy;

  // platform_profile
  final AsusPlatformSignal? platformProfile;

  // throttle_policy
  final AsusPlatformThrottlePolicySignal? throttlePolicy;

  AsusPlatformState copyWith({
    AsusPlatformEntityStatus? entityStatus,
    bool? isChargeLimitSupported,
    bool? isThrottlePolicySupported,
    AsusPlatformChargeLimitSignal? chargeLimit,
    AsusPlatformEppPolicySignal? eppPolicy,
    AsusPlatformSignal? platformProfile,
    AsusPlatformThrottlePolicySignal? throttlePolicy,
  }) {
    return AsusPlatformState(
      entityStatus: entityStatus ?? this.entityStatus,
      isChargeLimitSupported:
          isChargeLimitSupported ?? this.isChargeLimitSupported,
      isThrottlePolicySupported:
          isThrottlePolicySupported ?? this.isThrottlePolicySupported,
      chargeLimit: chargeLimit ?? this.chargeLimit,
      eppPolicy: eppPolicy ?? this.eppPolicy,
      platformProfile: platformProfile ?? this.platformProfile,
      throttlePolicy: throttlePolicy ?? this.throttlePolicy,
    );
  }

  @override
  List<Object?> get props => [
    entityStatus,
    isChargeLimitSupported,
    isThrottlePolicySupported,
    chargeLimit,
    eppPolicy,
    platformProfile,
    throttlePolicy,
  ];
}

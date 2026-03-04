part of 'asus_platform_cubit.dart';

class AsusPlatformState extends Equatable {
  const AsusPlatformState({
    this.isChargeLimitSupported = false,
    this.isThrottlePolicySupported = false,
    this.chargeLimit,
    this.eppPolicy,
    this.platformProfile,
    this.throttlePolicy,
  });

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
    bool? isChargeLimitSupported,
    bool? isThrottlePolicySupported,
    AsusPlatformChargeLimitSignal? chargeLimit,
    AsusPlatformEppPolicySignal? eppPolicy,
    AsusPlatformSignal? platformProfile,
    AsusPlatformThrottlePolicySignal? throttlePolicy,
  }) {
    return AsusPlatformState(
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
    isChargeLimitSupported,
    isThrottlePolicySupported,
    chargeLimit,
    eppPolicy,
    platformProfile,
    throttlePolicy,
  ];
}

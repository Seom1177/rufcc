part of 'asus_fan_bloc.dart';

sealed class AsusFanEvent {}

final class AsusFanEventGetCurves extends AsusFanEvent {}

final class AsusFanEventResetCurvesDefault extends AsusFanEvent {}

final class AsusFanEventSetProfile extends AsusFanEvent {
  AsusFanEventSetProfile({required this.profile});
  final RufPlatformProfile profile;
}

final class AsusFanEventSetCurve extends AsusFanEvent {
  AsusFanEventSetCurve({required this.curveData});
  final CurveDataPiece curveData;
}

final class AsusFanEventSetCurveToAll extends AsusFanEvent {
  AsusFanEventSetCurveToAll({
    required this.pwm,
    required this.temp,
    required this.enabled,
  });
  final List<int> pwm;
  final List<int> temp;
  final bool enabled;
}

final class AsusFanEventSetMultiFanViewMode extends AsusFanEvent {
  AsusFanEventSetMultiFanViewMode({required this.isMultiFanViewMode});
  final bool isMultiFanViewMode;
}

final class AsusFanEventSetSelectedFan extends AsusFanEvent {
  AsusFanEventSetSelectedFan({required this.selectedFan});
  final AsusFanSelected selectedFan;
}

final class _AsusFanEventSubscriptionUpdated extends AsusFanEvent {
  _AsusFanEventSubscriptionUpdated({
    this.lastOperation,
    this.profile,
    this.fanCurveCpu,
    this.fanCurveGpu,
    this.fanCurveMid,
    this.selectedFan,
  });
  final AsusFanCurvesResult? lastOperation;
  final RufPlatformProfile? profile;
  final CurveDataPiece? fanCurveCpu;
  final CurveDataPiece? fanCurveGpu;
  final CurveDataPiece? fanCurveMid;
  final AsusFanSelected? selectedFan;
}

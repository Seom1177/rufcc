part of 'asus_fan_bloc.dart';

// user will see one o multiple fan charts
// enum FanViewMode { single, multi }

// user will select one fan to edit if it choose single view mode
enum AsusFanSelected { cpu, gpu, mid, all }

class AsusFanState extends Equatable {
  const AsusFanState({
    this.selectedFan = AsusFanSelected.cpu,
    this.isMultiFanViewMode = true,
    this.profile = RufPlatformProfile.balanced,
    this.fanCurveCpu,
    this.fanCurveGpu,
    this.fanCurveMid,
  });
  final AsusFanSelected selectedFan;
  final bool isMultiFanViewMode;
  final RufPlatformProfile profile;
  final CurveDataPiece? fanCurveCpu;
  final CurveDataPiece? fanCurveGpu;
  final CurveDataPiece? fanCurveMid;

  AsusFanState copyWith({
    AsusFanSelected? selectedFan,
    bool? isMultiFanViewMode,
    RufPlatformProfile? profile,
    CurveDataPiece? fanCurveCpu,
    CurveDataPiece? fanCurveGpu,
    CurveDataPiece? fanCurveMid,
  }) {
    return AsusFanState(
      selectedFan: selectedFan ?? this.selectedFan,
      isMultiFanViewMode: isMultiFanViewMode ?? this.isMultiFanViewMode,
      profile: profile ?? this.profile,
      fanCurveCpu: fanCurveCpu ?? this.fanCurveCpu,
      fanCurveGpu: fanCurveGpu ?? this.fanCurveGpu,
      fanCurveMid: fanCurveMid ?? this.fanCurveMid,
    );
  }

  @override
  List<Object?> get props => [
    selectedFan,
    isMultiFanViewMode,
    profile,
    fanCurveCpu,
    fanCurveGpu,
    fanCurveMid,
  ];
}

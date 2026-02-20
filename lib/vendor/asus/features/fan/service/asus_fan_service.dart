import 'package:fl_chart/fl_chart.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class AsusFanService {
  AsusFanService._internal() {
    _initializeSupport();
    profile = latestCurves?.profile ?? RufPlatformProfile.balanced;
  }
  factory AsusFanService() => _instance;
  // Singleton pattern to maintain state across the application
  static final AsusFanService _instance = AsusFanService._internal();

  late RufPlatformProfile profile;
  bool? _isCpuFanSupported;
  bool? _isGpuFanSupported;
  bool? _isMidFanSupported;

  void _initializeSupport() {
    final fans = latestCurves?.fansCurves;
    if (fans != null) {
      _isCpuFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.cpu);
      _isGpuFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.gpu);
      _isMidFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.mid);
    }
  }

  Stream<FanCurvesAsusSignal> get curvesStream =>
      FanCurvesAsusSignal.rustSignalStream.map((s) => s.message);

  FanCurvesAsusSignal? get latestCurves =>
      FanCurvesAsusSignal.latestRustSignal?.message;

  bool get isCustomCurveEnabled {
    final state = latestCurves;
    if (state == null || state.fansCurves == null) return false;

    // Check if ALL supported fans have custom curve enabled
    final curves = state.fansCurves!;
    bool anySupported = false;

    if (isCpuFanSupported) {
      anySupported = true;
      final cpuCurve = curves.firstWhere(
        (e) => e.fan == FanCurvePUEnumPiece.cpu,
      );
      if (!cpuCurve.enabled) return false;
    }
    if (isGpuFanSupported) {
      anySupported = true;
      final gpuCurve = curves.firstWhere(
        (e) => e.fan == FanCurvePUEnumPiece.gpu,
      );
      if (!gpuCurve.enabled) return false;
    }
    if (isMidFanSupported) {
      anySupported = true;
      final midCurve = curves.firstWhere(
        (e) => e.fan == FanCurvePUEnumPiece.mid,
      );
      if (!midCurve.enabled) return false;
    }

    return anySupported;
  }

  bool get isCpuFanSupported {
    if (_isCpuFanSupported == null) _initializeSupport();
    return _isCpuFanSupported ?? false;
  }

  bool get isGpuFanSupported {
    if (_isGpuFanSupported == null) _initializeSupport();
    return _isGpuFanSupported ?? false;
  }

  bool get isMidFanSupported {
    if (_isMidFanSupported == null) _initializeSupport();
    return _isMidFanSupported ?? false;
  }

  CurveDataPiece? getCurve(FanCurvePUEnumPiece fan) {
    return latestCurves?.fansCurves?.firstWhere((e) => e.fan == fan);
  }

  CurveDataPiece get curveCpu => getCurve(FanCurvePUEnumPiece.cpu)!;
  CurveDataPiece get curveGpu => getCurve(FanCurvePUEnumPiece.gpu)!;
  CurveDataPiece get curveMid => getCurve(FanCurvePUEnumPiece.mid)!;

  void getFanCurvesAsus(RufPlatformProfile profile) {
    this.profile = profile;
    GetFanCurvesAsus(profile: profile).sendSignalToRust();
  }

  void resetFanCurvesDefaultAsus() {
    ResetFanCurvesDefaultAsus(profile: profile).sendSignalToRust();
  }

  void setFanCurveAsus(CurveDataPiece curveData) {
    SetFanCurveAsus(profile: profile, curveData: curveData).sendSignalToRust();
  }

  List<FlSpot> fancurveDataToFlSpot(CurveDataPiece curveData) {
    return List.generate(
      curveData.temp.length,
      (i) => FlSpot(
        curveData.temp[i].toDouble(),
        (curveData.pwm[i] * 100 / 255).roundToDouble(),
      ),
    );
  }

  List<int> getTempFromFlSpot({required List<FlSpot> spots}) {
    return spots.map((s) => s.x.toInt()).toList();
  }

  List<int> getPwmFromFlSpot({required List<FlSpot> spots}) {
    return spots.map((s) => (s.y * 255 / 100).toInt()).toList();
  }
}

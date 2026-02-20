import 'package:fl_chart/fl_chart.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

/// Service responsible for managing Asus fan curves and their profiles.
///
/// This service uses a singleton pattern to maintain the current profile state
/// across the application and handles the communication with the Rust backend
/// via Rinf signals.
class AsusFanService {
  AsusFanService._internal() {
    _initializeSupport();
    profile = latestCurves?.profile ?? RufPlatformProfile.balanced;
  }

  /// Factory constructor that returns the singleton instance of [AsusFanService].
  factory AsusFanService() => _instance;

  /// Singleton instance of the service.
  static final AsusFanService _instance = AsusFanService._internal();

  /// The currently active platform profile (Performance, Balanced, Low Power).
  late RufPlatformProfile profile;

  // Cached support flags to avoid re-calculating on every access.
  bool? _isCpuFanSupported;
  bool? _isGpuFanSupported;
  bool? _isMidFanSupported;

  /// Initializes support flags based on the available fan curves in the latest signal.
  void _initializeSupport() {
    final fans = latestCurves?.fansCurves;
    if (fans != null) {
      _isCpuFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.cpu);
      _isGpuFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.gpu);
      _isMidFanSupported = fans.any((e) => e.fan == FanCurvePUEnumPiece.mid);
    }
  }

  /// Stream of fan curve updates from the Rust backend.
  Stream<FanCurvesAsusSignal> get curvesStream =>
      FanCurvesAsusSignal.rustSignalStream.map((s) => s.message);

  /// Returns the latest received fan curve signal message, if any.
  FanCurvesAsusSignal? get latestCurves =>
      FanCurvesAsusSignal.latestRustSignal?.message;

  /// Checks if custom fan curves are enabled for ALL supported fans.
  ///
  /// Returns `true` only if every fan supported by the hardware has its
  /// [CurveDataPiece.enabled] flag set to `true`.
  bool get isCustomCurveEnabled {
    final state = latestCurves;
    if (state == null || state.fansCurves == null) return false;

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

  /// Returns `true` if the CPU fan is supported by the hardware.
  bool get isCpuFanSupported {
    if (_isCpuFanSupported == null) _initializeSupport();
    return _isCpuFanSupported ?? false;
  }

  /// Returns `true` if the GPU fan is supported by the hardware.
  bool get isGpuFanSupported {
    if (_isGpuFanSupported == null) _initializeSupport();
    return _isGpuFanSupported ?? false;
  }

  /// Returns `true` if the Middle fan is supported by the hardware.
  bool get isMidFanSupported {
    if (_isMidFanSupported == null) _initializeSupport();
    return _isMidFanSupported ?? false;
  }

  /// Retrieves the curve data for a specific fan type.
  CurveDataPiece? getCurve(FanCurvePUEnumPiece fan) {
    return latestCurves?.fansCurves?.firstWhere((e) => e.fan == fan);
  }

  /// Convenience getter for the CPU fan curve data.
  CurveDataPiece get curveCpu => getCurve(FanCurvePUEnumPiece.cpu)!;

  /// Convenience getter for the GPU fan curve data.
  CurveDataPiece get curveGpu => getCurve(FanCurvePUEnumPiece.gpu)!;

  /// Convenience getter for the Middle fan curve data.
  CurveDataPiece get curveMid => getCurve(FanCurvePUEnumPiece.mid)!;

  /// Requests fan curves from Rust for a specific platform profile.
  void getFanCurvesAsus(RufPlatformProfile profile) {
    this.profile = profile;
    GetFanCurvesAsus(profile: profile).sendSignalToRust();
  }

  /// Resets all fan curves to their factory defaults for the current profile.
  void resetFanCurvesDefaultAsus() {
    ResetFanCurvesDefaultAsus(profile: profile).sendSignalToRust();
  }

  /// Updates a specific fan curve in the Rust backend.
  void setFanCurveAsus(CurveDataPiece curveData) {
    SetFanCurveAsus(profile: profile, curveData: curveData).sendSignalToRust();
  }

  /// Converts [CurveDataPiece] format to a list of [FlSpot] for chart visualization.
  ///
  /// Transforms PWM values (0-255) to percentages (0-100).
  List<FlSpot> fancurveDataToFlSpot(CurveDataPiece curveData) {
    return List.generate(
      curveData.temp.length,
      (i) => FlSpot(
        curveData.temp[i].toDouble(),
        (curveData.pwm[i] * 100 / 255).roundToDouble(),
      ),
    );
  }

  /// Extracts temperature values from a list of chart spots.
  List<int> getTempFromFlSpot({required List<FlSpot> spots}) {
    return spots.map((s) => s.x.toInt()).toList();
  }

  /// Extracts and converts PWM values from a list of chart spots.
  ///
  /// Transforms percentages (0-100) back to PWM raw values (0-255).
  List<int> getPwmFromFlSpot({required List<FlSpot> spots}) {
    return spots.map((s) => (s.y * 255 / 100).toInt()).toList();
  }
}

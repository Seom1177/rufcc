import 'package:fl_chart/fl_chart.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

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

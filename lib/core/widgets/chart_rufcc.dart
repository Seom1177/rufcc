import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// A helper class to define the boundaries of the chart drawing area.
class _ChartBounds {
  _ChartBounds({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;
}

/// A customizable, interactive line chart designed for laptop fan curve configuration.
///
/// This widget allows users to drag points (spots) to define a relationship between
/// two integer values (typically Temperature vs Fan Speed). It enforces
/// strict monotonic rules to ensure the curve is technicaly valid for fan control.
class ChartRufcc extends StatefulWidget {
  const ChartRufcc({
    super.key,
    required this.spots,
    this.minX = 30,
    this.maxX = 100,
    this.minY = 0,
    this.maxY = 100,
    this.onSpotsChanged,
    this.barColor = Colors.blue,
    this.belowBarColor = const Color(0x332196F3),
    this.isCurved = true,
    this.curveSmoothness = 0.15,
    this.preventCurveOverShooting = true,
    this.xInterval = 10,
    this.yInterval = 10,
    this.showLabels = true,
    this.enabled = true,
  });

  /// The list of points to be displayed and manipulated on the chart.
  final List<FlSpot> spots;

  /// The minimum value for the X axis (e.g., minimum temperature).
  final double minX;

  /// The maximum value for the X axis (e.g., maximum temperature).
  final double maxX;

  /// The minimum value for the Y axis (e.g., 0% fan speed).
  final double minY;

  /// The maximum value for the Y axis (e.g., 100% fan speed).
  final double maxY;

  /// The horizontal distance between grid lines and labels.
  final double xInterval;

  /// The vertical distance between grid lines and labels.
  final double yInterval;

  /// Whether to show persistent value labels above each point.
  final bool showLabels;

  /// Whether the user can interact with the chart points.
  final bool enabled;

  /// How smooth the curve is between points (0.0 for straight lines, ~0.35 for standard curves).
  final double curveSmoothness;

  /// If true, prevents the curve from dipping below or rising above points unnecessarily.
  final bool preventCurveOverShooting;

  /// Callback triggered whenever a point is moved and the interaction ends.
  final Function(List<FlSpot>)? onSpotsChanged;

  /// The color of the main line.
  final Color barColor;

  /// The fill color below the line.
  final Color belowBarColor;

  /// Whether the line should be drawn as a curve or straight segments.
  final bool isCurved;

  @override
  State<ChartRufcc> createState() => _ChartRufccState();
}

class _ChartRufccState extends State<ChartRufcc> {
  late List<FlSpot> _spots;
  int? selectedSpotIndex;
  int? hoveredSpotIndex;
  final GlobalKey chartKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _spots = widget.spots
        .map((s) => FlSpot(s.x.roundToDouble(), s.y.roundToDouble()))
        .toList();
  }

  @override
  void didUpdateWidget(ChartRufcc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spots != oldWidget.spots && selectedSpotIndex == null) {
      setState(() {
        _spots = widget.spots
            .map((s) => FlSpot(s.x.roundToDouble(), s.y.roundToDouble()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainBar = LineChartBarData(
      spots: _spots,
      isCurved: widget.isCurved,
      curveSmoothness: widget.curveSmoothness,
      preventCurveOverShooting: widget.preventCurveOverShooting,
      color: widget.barColor,
      barWidth: 3,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final isSelected = index == selectedSpotIndex;
          final isHovered = index == hoveredSpotIndex;
          return FlDotCirclePainter(
            radius: isSelected ? 8 : (isHovered ? 6 : 4),
            color: isSelected
                ? Colors.redAccent
                : (isHovered
                      ? widget.barColor.withValues(alpha: 0.8)
                      : widget.barColor),
            strokeWidth: isSelected ? 3 : 2,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(show: true, color: widget.belowBarColor),
    );

    return MouseRegion(
      cursor: widget.enabled
          ? (selectedSpotIndex != null
                ? SystemMouseCursors.grabbing
                : (hoveredSpotIndex != null
                      ? SystemMouseCursors.grab
                      : SystemMouseCursors.basic))
          : SystemMouseCursors.basic,
      onHover: widget.enabled
          ? (event) => _handleHover(event.localPosition)
          : null,
      onExit: widget.enabled
          ? (_) => setState(() => hoveredSpotIndex = null)
          : null,
      child: GestureDetector(
        onPanStart: widget.enabled
            ? (details) => _handlePanStart(details.localPosition)
            : null,
        onPanUpdate: widget.enabled
            ? (details) => _handlePanUpdate(details.localPosition)
            : null,
        onPanEnd: widget.enabled ? (_) => _handlePanEnd() : null,
        child: LineChart(
          key: chartKey,
          LineChartData(
            minX: widget.minX,
            maxX: widget.maxX,
            minY: widget.minY,
            maxY: widget.maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              horizontalInterval: widget.yInterval,
              verticalInterval: widget.xInterval,
              getDrawingHorizontalLine: (value) => FlLine(
                color: Colors.grey.withValues(alpha: 0.15),
                strokeWidth: 1,
              ),
              getDrawingVerticalLine: (value) => FlLine(
                color: Colors.grey.withValues(alpha: 0.15),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: widget.xInterval,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${value.toInt()}°',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: widget.yInterval,
                  reservedSize: 35,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()}%',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            lineBarsData: [mainBar],
            lineTouchData: LineTouchData(
              enabled: true,
              handleBuiltInTouches:
                  false, // Usamos nuestro propio GestureDetector
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => widget.barColor.withValues(alpha: 0.05),
                tooltipBorderRadius: BorderRadius.circular(8),
                tooltipPadding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                tooltipMargin: 8,
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((barSpot) {
                    return LineTooltipItem(
                      '${barSpot.x.toInt()}°, ${barSpot.y.toInt()}%',
                      TextStyle(
                        color: widget.barColor.withValues(alpha: 0.9),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            showingTooltipIndicators: widget.showLabels
                ? _spots.asMap().entries.map((entry) {
                    return ShowingTooltipIndicators([
                      LineBarSpot(mainBar, 0, entry.value),
                    ]);
                  }).toList()
                : [],
          ),
        ),
      ),
    );
  }

  /// Updates the hovered spot index based on mouse position.
  void _handleHover(Offset position) {
    if (selectedSpotIndex != null) return;
    final index = _findClosestSpot(position, threshold: 30);
    if (index != hoveredSpotIndex) {
      setState(() => hoveredSpotIndex = index);
    }
  }

  /// Initiates the drag interaction if a spot is close to the touch/click position.
  void _handlePanStart(Offset position) {
    final index = _findClosestSpot(position, threshold: 40);
    if (index != null) {
      setState(() {
        selectedSpotIndex = index;
        hoveredSpotIndex = index;
      });
    }
  }

  /// Updates the selected spot's position while enforcing monotonic and boundary rules.
  ///
  /// Points are restricted so that:
  /// 1. Values are rounded to integers.
  /// 2. X values (Temperature) remain between their neighbors (min 1 unit distance).
  /// 3. Y values (Fan %) are clamped between neighbors (power never decreases).
  void _handlePanUpdate(Offset position) {
    if (selectedSpotIndex == null) return;

    final rawX = _pixelToChartX(position.dx);
    final rawY = _pixelToChartY(position.dy);

    if (rawX == null || rawY == null) return;

    final index = selectedSpotIndex!;

    // Monotonicity and Boundary rules (Integer based)
    int minX = widget.minX.toInt();
    int maxX = widget.maxX.toInt();
    int minY = widget.minY.toInt();
    int maxY = widget.maxY.toInt();

    // X Constraints (Temperature): Must stay between previous and next point
    if (index > 0) minX = _spots[index - 1].x.toInt() + 1;
    if (index < _spots.length - 1) maxX = _spots[index + 1].x.toInt() - 1;

    // Y Constraints (Speed): Cannot be lower than previous or higher than next
    if (index > 0) minY = _spots[index - 1].y.toInt();
    if (index < _spots.length - 1) maxY = _spots[index + 1].y.toInt();

    final int roundedX = rawX.round().clamp(minX, maxX);
    final int roundedY = rawY.round().clamp(minY, maxY);

    final newSpot = FlSpot(roundedX.toDouble(), roundedY.toDouble());

    if (_spots[index] != newSpot) {
      setState(() {
        _spots[index] = newSpot;
      });
    }
  }

  /// Ends the drag interaction and notifies the parent of the changes.
  void _handlePanEnd() {
    if (selectedSpotIndex != null) {
      widget.onSpotsChanged?.call(List.from(_spots));
      setState(() {
        selectedSpotIndex = null;
      });
    }
  }

  /// Finds the index of the spot closest to a pixel position within a given threshold.
  int? _findClosestSpot(Offset position, {double threshold = 40}) {
    final RenderBox? renderBox =
        chartKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;

    final bounds = _getChartBounds(renderBox.size);
    double minDistance = threshold;
    int? closestIndex;

    for (int i = 0; i < _spots.length; i++) {
      final spotPixel = _chartToPixel(_spots[i], bounds);
      final distance = (position - spotPixel).distance;
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    return closestIndex;
  }

  /// Converts a chart coordinate (spot) to local pixel coordinates.
  Offset _chartToPixel(FlSpot spot, _ChartBounds bounds) {
    final x =
        bounds.left +
        ((spot.x - widget.minX) / (widget.maxX - widget.minX)) * bounds.width;
    final y =
        bounds.top +
        bounds.height -
        ((spot.y - widget.minY) / (widget.maxY - widget.minY)) * bounds.height;
    return Offset(x, y);
  }

  /// Converts a horizontal pixel position to a chart X value.
  double? _pixelToChartX(double px) {
    final RenderBox? rb =
        chartKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return null;
    final bounds = _getChartBounds(rb.size);
    return widget.minX +
        ((px - bounds.left) / bounds.width) * (widget.maxX - widget.minX);
  }

  /// Converts a vertical pixel position to a chart Y value.
  double? _pixelToChartY(double py) {
    final RenderBox? rb =
        chartKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return null;
    final bounds = _getChartBounds(rb.size);
    return widget.minY +
        (1 - (py - bounds.top) / bounds.height) * (widget.maxY - widget.minY);
  }

  /// Calculates the drawing boundaries based on the widget size and axis padding.
  _ChartBounds _getChartBounds(Size size) {
    // Dynamic estimation of margins based on title configuration
    final leftPadding = widget.minY >= 100
        ? 45.0
        : 35.0; // Extra space for 3-digit labels
    const bottomPadding = 30.0;
    const topPadding = 10.0;
    const rightPadding = 10.0;

    return _ChartBounds(
      left: leftPadding,
      top: topPadding,
      width: (size.width - leftPadding - rightPadding).clamp(0, size.width),
      height: (size.height - topPadding - bottomPadding).clamp(0, size.height),
    );
  }
}

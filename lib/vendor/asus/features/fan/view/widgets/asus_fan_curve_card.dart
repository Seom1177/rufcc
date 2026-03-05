import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/core/widgets/chart_rufcc.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/fan/bloc/asus_fan_bloc.dart';
import 'package:rufcc/vendor/asus/features/fan/utils/asus_fan_curves_util.dart';

class MultiFanViewMode extends StatelessWidget {
  const MultiFanViewMode({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.select((AsusFanBloc bloc) => bloc.state);
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ListView(
          children: [
            if (state.fanCurveCpu != null)
              _FanCurveCard(
                title: l10n.fan_curve_title_cpu,
                curve: state.fanCurveCpu!,
                color: Colors.blue,
              ),
            if (state.fanCurveMid != null) ...[
              const SizedBox(height: 8),
              _FanCurveCard(
                title: l10n.fan_curve_title_mid,
                curve: state.fanCurveMid!,
                color: Colors.green,
              ),
            ],
            if (state.fanCurveGpu != null) ...[
              const SizedBox(height: 8),
              _FanCurveCard(
                title: l10n.fan_curve_title_gpu,
                curve: state.fanCurveGpu!,
                color: Colors.red,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SingleFanViewMode extends StatelessWidget {
  const SingleFanViewMode({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final selectedFan = context.select(
      (AsusFanBloc bloc) => bloc.state.selectedFan,
    );

    CurveDataPiece? curve;
    String title = '';
    Color color = colorScheme.primary;
    final bool isAll = selectedFan == AsusFanSelected.all;

    switch (selectedFan) {
      case AsusFanSelected.cpu:
        curve = context.select((AsusFanBloc bloc) => bloc.state.fanCurveCpu);
        title = l10n.fan_curve_title_cpu;
        color = Colors.blue;
      case AsusFanSelected.gpu:
        curve = context.select((AsusFanBloc bloc) => bloc.state.fanCurveGpu);
        title = l10n.fan_curve_title_gpu;
        color = Colors.red;
      case AsusFanSelected.mid:
        curve = context.select((AsusFanBloc bloc) => bloc.state.fanCurveMid);
        title = l10n.fan_curve_title_mid;
        color = Colors.green;
      case AsusFanSelected.all:
        curve = context.select((AsusFanBloc bloc) => bloc.state.fanCurveCpu);
        title = l10n.fan_curve_title_all;
        color = colorScheme.primary;
    }

    if (curve == null) {
      return const Center(child: Text('No curve data available for this fan'));
    }

    return Expanded(
      child: _FanCurveCard(
        key: ValueKey(selectedFan),
        title: title,
        curve: curve,
        color: color,
        applyToAll: isAll,
        isExpandedLayout: true,
        showSegmentedControl: true,
      ),
    );
  }
}

class _FanCurveCard extends StatelessWidget {
  const _FanCurveCard({
    super.key,
    required this.title,
    required this.curve,
    required this.color,
    this.applyToAll = false,
    this.isExpandedLayout = false,
    this.showSegmentedControl = false,
  });
  final String title;
  final CurveDataPiece curve;
  final Color color;
  final bool applyToAll;
  final bool isExpandedLayout;
  final bool showSegmentedControl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final effectiveColor = curve.enabled ? color : color.withValues(alpha: 0.5);
    final spots = fancurveDataToFlSpot(curve);
    final bloc = context.read<AsusFanBloc>();
    final state = context.select((AsusFanBloc bloc) => bloc.state);
    bool isActive = curve.enabled;

    if (applyToAll) {
      // check if all curves are enabled
      final isCpuEnabled = state.fanCurveCpu?.enabled ?? true;
      final isMidEnabled = state.fanCurveMid?.enabled ?? true;
      final isGpuEnabled = state.fanCurveGpu?.enabled ?? true;
      isActive = isCpuEnabled && isMidEnabled && isGpuEnabled;
    }

    final chart = ChartRufcc(
      barColor: effectiveColor,
      belowBarColor: effectiveColor.withValues(alpha: 0.3),
      spots: spots,
      enabled: isActive,
      onSpotsChanged: (newSpots) {
        if (applyToAll) {
          bloc.add(
            AsusFanEventSetCurveToAll(
              temp: getTempFromFlSpot(spots: newSpots),
              pwm: getPwmFromFlSpot(spots: newSpots),
              enabled: isActive,
            ),
          );
          return;
        }
        bloc.add(
          AsusFanEventSetCurve(
            curveData: curve.copyWith(
              temp: getTempFromFlSpot(spots: newSpots),
              pwm: getPwmFromFlSpot(spots: newSpots),
            ),
          ),
        );
      },
    );

    return ContainerRufcc(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: Column(
          children: [
            if (showSegmentedControl) ...[
              const SizedBox(height: 8),
              SegmentedButton<AsusFanSelected>(
                segments: [
                  if (state.fanCurveCpu != null)
                    ButtonSegment(
                      icon: const Icon(LucideIcons.cpu),
                      value: AsusFanSelected.cpu,
                      label: Text(l10n.fan_curve_label_cpu),
                    ),
                  if (state.fanCurveMid != null)
                    ButtonSegment(
                      icon: const Icon(LucideIcons.microchip),
                      value: AsusFanSelected.mid,
                      label: Text(l10n.fan_curve_label_mid),
                    ),
                  if (state.fanCurveGpu != null)
                    ButtonSegment(
                      icon: const Icon(LucideIcons.gpu),
                      value: AsusFanSelected.gpu,
                      label: Text(l10n.fan_curve_label_gpu),
                    ),
                  ButtonSegment(
                    icon: const Icon(LucideIcons.fan),
                    value: AsusFanSelected.all,
                    label: Text(l10n.fan_curve_label_all),
                  ),
                ],
                selected: {state.selectedFan},
                onSelectionChanged: (values) {
                  bloc.add(
                    AsusFanEventSetSelectedFan(selectedFan: values.first),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
            Center(
              child: Row(
                children: [
                  Checkbox(
                    value: isActive,
                    onChanged: (value) {
                      if (applyToAll) {
                        bloc.add(
                          AsusFanEventSetCurveToAll(
                            temp: getTempFromFlSpot(spots: spots),
                            pwm: getPwmFromFlSpot(spots: spots),
                            enabled: value!,
                          ),
                        );
                        return;
                      }
                      bloc.add(
                        AsusFanEventSetCurve(
                          curveData: curve.copyWith(enabled: value!),
                        ),
                      );
                    },
                  ),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (isExpandedLayout)
              Expanded(child: chart)
            else
              SizedBox(height: 300, child: chart),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

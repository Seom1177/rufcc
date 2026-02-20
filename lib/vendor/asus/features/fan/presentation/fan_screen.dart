import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/chart_rufcc.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/fan/service/asus_fan_service.dart';

class FanScreen extends StatefulWidget {
  const FanScreen({super.key});

  @override
  State<FanScreen> createState() => _FanScreenState();
}

class _FanScreenState extends State<FanScreen> {
  final _service = AsusFanService();

  @override
  void initState() {
    super.initState();
    // Fetch initial data only once when entering the screen
    _service.getFanCurvesAsus(_service.profile);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<FanCurvesAsusSignal>(
      stream: _service.curvesStream,
      initialData: _service.latestCurves,
      builder: (context, snapshot) {
        final signal = snapshot.data;
        if (signal == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            _ProfileSelector(service: _service, l10n: l10n),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ListView(
                  children: [
                    if (_service.isCpuFanSupported)
                      _FanCurveCard(
                        title: l10n.fan_curves_cpu_profile,
                        curve: _service.curveCpu,
                        color: Colors.blue,
                        service: _service,
                      ),
                    if (_service.isMidFanSupported) ...[
                      const SizedBox(height: 8),
                      _FanCurveCard(
                        title: l10n.fan_curves_mid_profile,
                        curve: _service.curveMid,
                        color: Colors.green,
                        service: _service,
                      ),
                    ],
                    if (_service.isGpuFanSupported) ...[
                      const SizedBox(height: 8),
                      _FanCurveCard(
                        title: l10n.fan_curves_gpu_profile,
                        curve: _service.curveGpu,
                        color: Colors.red,
                        service: _service,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            _BottomControls(service: _service, l10n: l10n),
          ],
        );
      },
    );
  }
}

class _ProfileSelector extends StatelessWidget {
  const _ProfileSelector({required this.service, required this.l10n});
  final AsusFanService service;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return ContainerRufcc(
      child: Row(
        spacing: 16,
        children: [
          SelectableText(
            l10n.power_settings_label_platform_profile,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          StyledDropdownMenu(
            leadingIcon: Icon(
              service.profile == RufPlatformProfile.performance
                  ? LucideIcons.gauge
                  : service.profile == RufPlatformProfile.balanced
                  ? LucideIcons.scale
                  : LucideIcons.leaf,
            ),
            initialSelection: service.profile,
            onSelected: (value) {
              if (value != null) {
                service.getFanCurvesAsus(value);
              }
            },
            dropdownMenuEntries: [
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.gauge),
                value: RufPlatformProfile.performance,
                label: l10n.power_settings_platform_profile_performance,
              ),
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.scale),
                value: RufPlatformProfile.balanced,
                label: l10n.power_settings_platform_profile_balanced,
              ),
              DropdownMenuEntry(
                leadingIcon: const Icon(LucideIcons.leaf),
                value: RufPlatformProfile.lowPower,
                label: l10n.power_settings_platform_profile_low_power,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FanCurveCard extends StatelessWidget {
  const _FanCurveCard({
    required this.title,
    required this.curve,
    required this.color,
    required this.service,
  });
  final String title;
  final CurveDataPiece curve;
  final Color color;
  final AsusFanService service;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = curve.enabled ? color : Colors.blueGrey;

    return ContainerRufcc(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: ChartRufcc(
                barColor: effectiveColor,
                belowBarColor: effectiveColor.withValues(alpha: 0.3),
                spots: service.fancurveDataToFlSpot(curve),
                enabled: curve.enabled,
                onSpotsChanged: (newSpots) {
                  service.setFanCurveAsus(
                    curve.copyWith(
                      temp: service.getTempFromFlSpot(spots: newSpots),
                      pwm: service.getPwmFromFlSpot(spots: newSpots),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls({required this.service, required this.l10n});
  final AsusFanService service;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return ContainerRufcc(
      child: Row(
        children: [
          Checkbox(
            value: service.isCustomCurveEnabled,
            onChanged: (value) {
              if (value == null) return;
              if (service.isCpuFanSupported) {
                service.setFanCurveAsus(
                  service.curveCpu.copyWith(enabled: value),
                );
              }
              if (service.isMidFanSupported) {
                service.setFanCurveAsus(
                  service.curveMid.copyWith(enabled: value),
                );
              }
              if (service.isGpuFanSupported) {
                service.setFanCurveAsus(
                  service.curveGpu.copyWith(enabled: value),
                );
              }
            },
          ),
          Text(l10n.fan_curves_apply_custom),
          const Spacer(),
          SizedBox(
            height: 42,
            width: 225,
            child: FilledButton(
              onPressed: () {
                service.resetFanCurvesDefaultAsus();
              },
              child: Text(l10n.fan_curves_factory_defaults),
            ),
          ),
        ],
      ),
    );
  }
}

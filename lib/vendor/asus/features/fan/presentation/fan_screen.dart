import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/widgets/chart_rufcc.dart';
import 'package:rufcc/core/widgets/container_rufcc.dart';
import 'package:rufcc/core/widgets/dropdown_rufcc.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class FanScreen extends StatefulWidget {
  const FanScreen({super.key});

  @override
  State<FanScreen> createState() => _FanScreenState();
}

class _FanScreenState extends State<FanScreen> {
  // Values to chart
  List<FlSpot> spots = [
    const FlSpot(30, 0),
    const FlSpot(45, 10),
    const FlSpot(60, 25),
    const FlSpot(75, 50),
    const FlSpot(85, 75),
    const FlSpot(95, 100),
  ];

  RufPlatformProfile selectedProfile = RufPlatformProfile.lowPower;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final themeColor = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        ContainerRufcc(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 16,
            children: [
              SelectableText(
                l10n.power_settings_label_platform_profile,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              StyledDropdownMenu(
                leadingIcon: Icon(
                  selectedProfile == RufPlatformProfile.performance
                      ? LucideIcons.gauge
                      : selectedProfile == RufPlatformProfile.balanced
                      ? LucideIcons.scale
                      : LucideIcons.leaf,
                ),
                initialSelection: selectedProfile,
                onSelected: (value) {
                  setState(() {
                    selectedProfile = value!;
                  });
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
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ListView(
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: ContainerRufcc(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 0,
                          ),
                          child: Column(
                            children: [
                              Text(
                                l10n.fan_curves_cpu_profile,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                height: 250,
                                child: ChartRufcc(
                                  barColor: Colors.blue,
                                  belowBarColor: Colors.blue.withValues(
                                    alpha: 0.3,
                                  ),
                                  spots: spots,
                                  onSpotsChanged: (newSpots) {
                                    setState(() {
                                      // TODO: Implement the logic to update the fan speed
                                      spots = newSpots;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (true)
                      Expanded(
                        child: ContainerRufcc(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 0,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  l10n.fan_curves_mid_profile,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  height: 250,
                                  child: ChartRufcc(
                                    barColor: Colors.green,
                                    belowBarColor: Colors.green.withValues(
                                      alpha: 0.3,
                                    ),
                                    spots: spots,
                                    onSpotsChanged: (newSpots) {
                                      setState(() {
                                        // TODO: Implement the logic to update the fan speed
                                        spots = newSpots;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // const Spacer(),
                    Expanded(
                      flex: 2,

                      child: ContainerRufcc(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 0,
                          ),
                          child: Column(
                            children: [
                              Text(
                                l10n.fan_curves_gpu_profile,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                height: 250,
                                child: ChartRufcc(
                                  barColor: Colors.red,
                                  belowBarColor: Colors.red.withValues(
                                    alpha: 0.3,
                                  ),
                                  spots: spots,
                                  onSpotsChanged: (newSpots) {
                                    setState(() {
                                      // TODO: Implement the logic to update the fan speed
                                      spots = newSpots;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // const Spacer(),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ContainerRufcc(
          child: Row(
            children: [
              Checkbox(value: true, onChanged: (value) {}),
              Text(l10n.fan_curves_apply_custom),
              Spacer(),
              SizedBox(
                height: 42,
                width: 225,
                child: FilledButton(
                  onPressed: () {},
                  child: Text(l10n.fan_curves_factory_defaults),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

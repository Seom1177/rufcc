import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/vendor/asus/features/platform/cubit/asus_platform_cubit.dart';

class AsusChargeLimitSetting extends StatefulWidget {
  const AsusChargeLimitSetting({super.key});

  @override
  State<AsusChargeLimitSetting> createState() => _AsusChargeLimitSettingState();
}

class _AsusChargeLimitSettingState extends State<AsusChargeLimitSetting> {
  final int divisions = (100 - 20) ~/ 5;
  double? _draggingValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final double currentValue = context.select(
      (AsusPlatformCubit bloc) =>
          bloc.state.chargeLimit!.currentChargeLimit!.toDouble(),
    );
    return Row(
      children: [
        SelectableText(
          '${l10n.power_settings_label_battery_charge_limit}: ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(currentValue.round().toString()),
        Flexible(
          child: Slider(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 0, 12),
            value: _draggingValue ?? currentValue,
            max: 100,
            min: 20,
            label: currentValue.round().toString(),
            divisions: divisions,
            onChanged: (double value) {
              setState(() {
                _draggingValue = value;
              });
            },
            onChangeEnd: (double value) {
              context.read<AsusPlatformCubit>().setChargeLimit(value.round());
              setState(() {
                _draggingValue = null;
              });
            },
          ),
        ),
      ],
    );
  }
}

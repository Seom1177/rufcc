import 'package:flutter/material.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/power/service/asus_platform_service.dart';

class AsusChargeLimitSetting extends StatefulWidget {
  const AsusChargeLimitSetting({super.key, required this.service});
  final AsusPlatformService service;

  @override
  State<AsusChargeLimitSetting> createState() => _AsusChargeLimitSettingState();
}

class _AsusChargeLimitSettingState extends State<AsusChargeLimitSetting> {
  final int divisions = (100 - 20) ~/ 5;
  double? _draggingValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<AsusPlatformChargeLimitSignal>(
      stream: widget.service.chargeLimitStream,
      initialData: widget.service.latestChargeLimit,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data;
        if (signal == null) {
          return Container();
        }
        final currentValue =
            _draggingValue ?? signal.currentChargeLimit!.toDouble();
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
                value: currentValue,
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
                  widget.service.setChargeLimit(value.round());
                  setState(() {
                    _draggingValue = null;
                  });
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

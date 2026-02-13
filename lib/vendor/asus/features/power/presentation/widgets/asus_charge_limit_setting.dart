import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rufcc/core/config/contans.dart';
import 'package:rufcc/vendor/asus/features/power/services/asus_charge_limit_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class AsusChargeLimitSetting extends StatefulWidget {
  const AsusChargeLimitSetting({super.key});

  @override
  State<AsusChargeLimitSetting> createState() => _AsusChargeLimitSettingState();
}

class _AsusChargeLimitSettingState extends State<AsusChargeLimitSetting> {
  late final int divisions;
  double? _draggingValue;
  late Timer _refreshTimer;

  @override
  void initState() {
    super.initState();
    divisions = (100 - 20) ~/ 5;

    // Refresh charge limit value every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: timerInterval), (
      timer,
    ) {
      getAsusPlatformChargeLimit();
    });
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder(
      stream: rust.AsusPlatformChargeLimitSignal.rustSignalStream,
      initialData: rust.AsusPlatformChargeLimitSignal.latestRustSignal,
      builder: (context, asyncSnapshot) {
        final signal = asyncSnapshot.data?.message;
        if (signal == null) {
          return Container();
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SelectableText(
              '${l10n.power_settings_label_battery_charge_limit}: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            // TODO: add button to one_charge... 80% 100%
            Text(
              (_draggingValue ?? signal.currentChargeLimit!.toDouble())
                  .round()
                  .toString(),
            ),
            Flexible(
              child: Slider(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 0, 12),
                value: _draggingValue ?? signal.currentChargeLimit!.toDouble(),
                max: 100,
                min: 20,
                label: (_draggingValue ?? signal.currentChargeLimit!.toDouble())
                    .round()
                    .toString(),
                divisions: divisions,
                onChanged: (double value) {
                  setState(() {
                    _draggingValue = value;
                  });
                },
                onChangeEnd: (double value) {
                  setAsusPlatformChargeLimit(chargeLimit: value.round());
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

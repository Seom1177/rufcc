import 'package:flutter/material.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;

class ChargeLimitSetting extends StatefulWidget {
  const ChargeLimitSetting({super.key});

  @override
  State<ChargeLimitSetting> createState() => _ChargeLimitSettingState();
}

class _ChargeLimitSettingState extends State<ChargeLimitSetting> {
  late final int divisions;

  @override
  void initState() {
    super.initState();
    divisions = (100 - 20) ~/ 5;
  }

  @override
  void dispose() {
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
          mainAxisAlignment: .start,
          children: [
            SelectableText(
              '${l10n.power_settings_label_battery_charge_limit}: ',
              style: const TextStyle(fontWeight: .bold),
            ),
            // TODO: add button to one_charge... 80% 100%
            Text(signal.currentChargeLimit!.round().toString()),
            Flexible(
              child: Slider(
                padding: .fromLTRB(24, 4, 0, 4),
                // onChangeEnd: (value) => setState(() {}),
                // onChangeStart: (value) => setState(() {}),
                value: signal.currentChargeLimit!.toDouble(),
                max: 100,
                min: 20,
                label: signal.currentChargeLimit!.round().toString(),
                divisions: divisions,
                onChanged: (double value) {
                  setState(() {
                    // TODO: implement set charge limit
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

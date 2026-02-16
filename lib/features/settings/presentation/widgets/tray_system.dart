import 'package:flutter/material.dart';
import 'package:rufcc/features/settings/service/systray_service.dart';
import 'package:rufcc/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class TraySystemSettings extends StatefulWidget {
  const TraySystemSettings({super.key});

  @override
  State<TraySystemSettings> createState() => _TraySystemSettingsState();
}

class _TraySystemSettingsState extends State<TraySystemSettings> {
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
    return StreamBuilder(
      stream: SystrayStateSignal.rustSignalStream,
      initialData: SystrayStateSignal.latestRustSignal,
      builder: (context, snapshot) {
        final state = snapshot.data?.message;
        if (state == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Row(
          children: [
            SelectableText(
              AppLocalizations.of(context)!.app_setting_systray_label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (!state.isSupported) const SizedBox(width: 8),
            if (!state.isSupported)
              SelectableText(
                '(${AppLocalizations.of(context)!.not_supported})',
                style: const TextStyle(color: Colors.grey),
              ),
            const Spacer(),
            Switch(
              value: state.isEnabled && state.isSupported,
              onChanged: (value) {
                setState(() {
                  if (state.isSupported) {
                    setSystrayEnabled(value);
                  }
                });
              },
            ),
          ],
        );
      },
    );
  }
}

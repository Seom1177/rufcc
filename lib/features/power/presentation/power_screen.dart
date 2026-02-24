import 'package:flutter/material.dart';
import 'package:rufcc/vendor/asus/features/platform/presentation/asus_power_screen.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/bindings.dart';

class PowerSettingsScreen extends StatelessWidget {
  const PowerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Column(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            l10n.power_settings_label,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          // Note: above we can add some features avaliable on all vendors
          const _GetVendorFeatures(),
        ],
      ),
    );
  }
}

class _GetVendorFeatures extends StatelessWidget {
  const _GetVendorFeatures();

  @override
  Widget build(BuildContext context) {
    final OEM? vendor = SystemInfoSignal.latestRustSignal?.message.vendor.oem;

    // Load screen with vendor features
    switch (vendor) {
      case OEM.asus:
        return const AsusPowerSettingsScreen();
      default:
        return const SizedBox.shrink();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'widgets/system_info_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the static system info from Rust
    final systemInfo = rust.SystemInfoSignal.latestRustSignal?.message;

    return SingleChildScrollView(
      child: Column(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.hardware_overview,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 300, child: SystemInfoCard(info: systemInfo)),
        ],
      ),
    );
  }
}

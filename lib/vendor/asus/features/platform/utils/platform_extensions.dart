import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

extension RufCPUEPPExtension on RufCPUEPP {
  String toLocalizedLabel(AppLocalizations l10n) {
    return switch (this) {
      RufCPUEPP.defaultCpu => l10n.power_epp_option_default,
      RufCPUEPP.performance => l10n.power_epp_option_performance,
      RufCPUEPP.balancePerformance => l10n.power_epp_option_balance_performance,
      RufCPUEPP.balancePower => l10n.power_epp_option_balance_power,
      RufCPUEPP.power => l10n.power_epp_option_power,
    };
  }
}

extension RufPlatformProfileExtension on RufPlatformProfile {
  String toLocalizedLabel(AppLocalizations l10n) {
    return switch (this) {
      RufPlatformProfile.performance => l10n.power_platform_profile_performance,
      RufPlatformProfile.balanced => l10n.power_platform_profile_balanced,
      RufPlatformProfile.lowPower => l10n.power_platform_profile_low_power,
      RufPlatformProfile.custom => l10n.power_platform_profile_custom,
    };
  }

  IconData get icon {
    return switch (this) {
      RufPlatformProfile.performance => LucideIcons.gauge,
      RufPlatformProfile.balanced => LucideIcons.scale,
      RufPlatformProfile.lowPower => LucideIcons.leaf,
      RufPlatformProfile.custom => LucideIcons.settings,
    };
  }
}

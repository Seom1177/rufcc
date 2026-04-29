import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

Icon getIconGpuMode(GpuMode mode) {
  switch (mode) {
    case GpuMode.hybrid:
      return const Icon(LucideIcons.bolt);
    case GpuMode.integrated:
      return const Icon(LucideIcons.leaf);
    case GpuMode.ultimate:
      return const Icon(LucideIcons.rocket);
    default:
      return const Icon(LucideIcons.bug);
  }
}

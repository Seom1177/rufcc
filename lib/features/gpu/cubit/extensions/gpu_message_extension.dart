import 'package:flutter/widgets.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/features/gpu/cubit/gpu_cubit.dart';

extension GpuMessage on GpuRouterState {
  /// Returns a localized message for the last operation performed.
  String? getLocalizedMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // We check both backends for the last operation
    final asusdOp = asusdGraphicsState.lastOperation;
    final cardwireOp = cardwireGraphicsState.lastOperation;

    // Determine which one is more recent or relevant
    // For now, let's just pick based on backendSelected or if one is not 'init'
    final lastOp = backendSelected == GpuBackend.asusd ? asusdOp : cardwireOp;

    final isSuccess = lastOp.status == StatusOperationPiece.success;

    if (lastOp.operation == GraphicsOperation.init ||
        (lastOp.operation == GraphicsOperation.get &&
            lastOp.status != StatusOperationPiece.success)) {
      return null;
    }

    switch (lastOp.operation) {
      case GraphicsOperation.set:
        return isSuccess ? l10n.gpu_set_success : l10n.gpu_set_error;
      default:
        return null;
    }
  }
}

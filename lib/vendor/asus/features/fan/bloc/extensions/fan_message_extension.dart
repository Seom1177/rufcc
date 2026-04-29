import 'package:flutter/widgets.dart';
import 'package:rufcc/core/l10n/app_localizations.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';
import 'package:rufcc/vendor/asus/features/fan/bloc/asus_fan_bloc.dart';

extension AsusFanMessage on AsusFanState {
  /// Returns a localized message for the last operation performed.
  String? getLocalizedMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSuccess = lastOperation.status == StatusOperationPiece.success;

    if (lastOperation.operation == AsusFanCurvesOperation.init ||
        (lastOperation.operation == AsusFanCurvesOperation.get &&
            lastOperation.status == StatusOperationPiece.success)) {
      return null;
    }

    switch (lastOperation.operation) {
      case AsusFanCurvesOperation.get:
        return isSuccess
            ? l10n.fan_curve_get_success
            : l10n.fan_curve_get_error;
      case AsusFanCurvesOperation.set:
        return isSuccess
            ? l10n.fan_curve_set_success
            : l10n.fan_curve_set_error;
      case AsusFanCurvesOperation.setToAll:
        return isSuccess
            ? l10n.fan_curve_set_to_all_success
            : l10n.fan_curve_set_to_all_error;
      case AsusFanCurvesOperation.reset:
        return isSuccess
            ? l10n.fan_curve_reset_success
            : l10n.fan_curve_reset_error;
      case AsusFanCurvesOperation.update:
        return isSuccess ? null : l10n.fan_curve_get_error;
      default:
        return null;
    }
  }
}

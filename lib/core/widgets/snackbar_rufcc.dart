import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

void showSnackBarRufcc({
  required BuildContext context,
  required StatusOperationPiece status,
  required String message,
}) {
  late final Icon icon;
  switch (status) {
    case StatusOperationPiece.error:
      icon = const Icon(
        LucideIcons.circleX,
        color: Color.fromARGB(255, 255, 0, 0),
      );
      break;
    case StatusOperationPiece.warning:
      icon = const Icon(
        LucideIcons.circleAlert,
        color: Color.fromARGB(130, 255, 153, 0),
      );
      break;
    default:
      icon = const Icon(
        LucideIcons.circleCheck,
        color: Color.fromARGB(133, 0, 255, 42),
      );
      break;
  }
  ScaffoldMessenger.of(context).removeCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        spacing: 8,
        children: [
          icon,
          Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
      showCloseIcon: true,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

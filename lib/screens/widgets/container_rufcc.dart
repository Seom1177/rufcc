import 'package:flutter/material.dart';
import 'package:rufcc/config/constants/my_themes.dart';

class ContainerRufcc extends StatelessWidget {
  final Widget child;
  // const MainLayout({super.key, required this.child});
  const ContainerRufcc({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
          borderRadius: globaBorderRadiuscircular,
          child: SizedBox(
            child: Container(
              padding: const .directional(start: 10, end: 10, bottom: 8, top: 8),
              color: colorScheme.surfaceContainerLow,
              child: child,
            ),
          ),
        );
  }
}

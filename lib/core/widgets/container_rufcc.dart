import 'package:flutter/material.dart';

class ContainerRufcc extends StatelessWidget {
  // const MainLayout({super.key, required this.child});
  const ContainerRufcc({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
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

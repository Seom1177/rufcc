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
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
          color: colorScheme.surfaceContainerLow,
          child: child,
        ),
      ),
    );
  }
}

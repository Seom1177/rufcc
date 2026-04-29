import 'package:flutter/material.dart';
import 'package:rufcc/src/bindings/signals/signals.dart';

class GpuItem {
  const GpuItem({
    required this.name,
    required this.description,
    required this.icon,
    required this.value,
  });
  final String name;
  final String description;
  final IconData icon;
  final GpuMode value;
}

class GpuSwitcherWidget extends StatelessWidget {
  const GpuSwitcherWidget({
    super.key,
    required this.selectedGpuMode,
    this.queuedGpuMode = GpuMode.unknown,
    required this.availableGpuModes,
    this.onSelected,
  });
  final GpuMode selectedGpuMode;
  final GpuMode queuedGpuMode;
  final ValueChanged<GpuMode>? onSelected;
  final List<GpuItem> availableGpuModes;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      runSpacing: 24,
      spacing: 24,
      alignment: WrapAlignment.center,
      children: availableGpuModes.map((item) {
        final isSelected = selectedGpuMode == item.value;
        final isQueued = queuedGpuMode == item.value;
        return _GpuCard(
          item: item,
          isSelected: isSelected,
          isQueued: isQueued,
          onTap: onSelected != null ? () => onSelected!(item.value) : null,
        );
      }).toList(),
    );
  }
}

class _GpuCard extends StatefulWidget {
  const _GpuCard({
    required this.item,
    required this.isSelected,
    this.isQueued = false,
    this.onTap,
  });

  final GpuItem item;
  final bool isSelected;
  final bool isQueued;
  final VoidCallback? onTap;

  @override
  State<_GpuCard> createState() => _GpuCardState();
}

class _GpuCardState extends State<_GpuCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = colorScheme.primary;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 280,
              height: 300,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: widget.isSelected
                      ? accentColor
                      : (_isHovered
                            ? accentColor.withValues(alpha: .4)
                            : Colors.transparent),
                  width: 2,
                ),
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: .2),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  // GPU Chip Icon representation
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.isSelected
                            ? accentColor
                            : colorScheme.outline,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      widget.item.icon,
                      size: 40,
                      color: widget.isSelected
                          ? accentColor
                          : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    widget.item.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Text(
                        widget.item.description,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isQueued)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: colorScheme.secondary),
                  ),
                  child: Icon(
                    Icons.restart_alt,
                    size: 14,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

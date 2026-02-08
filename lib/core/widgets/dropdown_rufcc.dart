import 'package:flutter/material.dart';

class StyledDropdownMenu<T> extends StatelessWidget {
  const StyledDropdownMenu({
    super.key,
    this.width = 225,
    required this.initialSelection,
    required this.onSelected,
    required this.dropdownMenuEntries,
    this.leadingIcon,
    this.enableSearch = false,
    this.requestFocusOnTap = false,
    this.enabled = true,
  });
  final double width;
  final T initialSelection;
  final ValueChanged<T?>? onSelected;
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;
  final Widget? leadingIcon;
  final bool enableSearch;
  final bool requestFocusOnTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      width: width,
      inputDecorationTheme: InputDecorationTheme(
        constraints: const BoxConstraints.tightFor(height: 45),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      enableSearch: enableSearch,
      requestFocusOnTap: requestFocusOnTap,
      initialSelection: initialSelection,
      onSelected: onSelected,
      leadingIcon: leadingIcon,
      dropdownMenuEntries: dropdownMenuEntries,
      enabled: enabled,
    );
  }
}

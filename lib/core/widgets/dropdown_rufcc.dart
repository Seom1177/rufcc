import 'package:flutter/material.dart';
import 'package:rufcc/core/config/my_themes.dart';

class StyledDropdownMenu<T> extends StatelessWidget {
  final double width;
  final T initialSelection;
  final ValueChanged<T?>? onSelected;
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;
  final Widget? leadingIcon;
  final bool enableSearch;
  final bool requestFocusOnTap;

  const StyledDropdownMenu({
    super.key,
    this.width = 200,
    required this.initialSelection,
    required this.onSelected,
    required this.dropdownMenuEntries,
    this.leadingIcon,
    this.enableSearch = false,
    this.requestFocusOnTap = false,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      width: width,
      inputDecorationTheme: InputDecorationTheme(
        constraints: const BoxConstraints.tightFor(height: 45),
        border: OutlineInputBorder(borderRadius: globaBorderRadiuscircular),
      ),
      enableSearch: enableSearch,
      requestFocusOnTap: requestFocusOnTap,
      initialSelection: initialSelection,
      onSelected: onSelected,
      leadingIcon: leadingIcon,
      dropdownMenuEntries: dropdownMenuEntries,
    );
  }
}

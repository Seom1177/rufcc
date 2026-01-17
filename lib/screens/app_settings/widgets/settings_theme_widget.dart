import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rufcc/config/constants/my_themes.dart';
import 'package:rufcc/providers/theme_provider.dart';
import 'package:rufcc/screens/widgets/container_rufcc.dart';

class SettingsThemeWidget extends ConsumerWidget {
  const SettingsThemeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(themeControllerProvider);
    final controller = ref.read(themeControllerProvider.notifier);

    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;

    void onChangeDropdownMenu(AppThemeMode? value) {
      if (value == null) return;
      controller.setMode(value);
    }

    return Column(
      crossAxisAlignment: .start,
      spacing: 10,
      children: [
        ContainerRufcc(
          child: Row(
            mainAxisAlignment: .start,
            // alignment: .spaceBetween,
            children: [
              const SelectableText(
                'Select theme',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              DropdownMenu(
                inputDecorationTheme: InputDecorationTheme(
                  constraints: const BoxConstraints.tightFor(height: 45),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                enableSearch: false,
                requestFocusOnTap: false,
                initialSelection: state.mode,
                onSelected: onChangeDropdownMenu,
                dropdownMenuEntries: <DropdownMenuEntry<AppThemeMode>>[
                  DropdownMenuEntry(
                    value: AppThemeMode.system,
                    label: 'System (${isDarkSystem ? "Dark" : "Light"})',
                  ),
                  const DropdownMenuEntry(value: AppThemeMode.light, label: 'Light'),
                  const DropdownMenuEntry(value: AppThemeMode.dark, label: 'Dark'),
                ],
              ),
            ],
          ),
        ),

        ContainerRufcc(
          child: Row(
            children: [
              const SelectableText(
                'Accent color',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Wrap(
                  runSpacing: 15,
                  crossAxisAlignment: .center,
                  alignment: .end,
                  children: Colors.primaries
                      .map(
                        (seed) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _ColorItem(
                            color: seed,
                            selected: state.seedColor == seed,
                            onTap: () => controller.setSeedColor(seed),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorItem extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ColorItem({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: globaBorderRadiuscircular,
      child: CircleAvatar(
        radius: 18,
        backgroundColor: color,
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : null,
      ),
    );
  }
}

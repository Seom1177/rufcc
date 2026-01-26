import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rufcc/config/constants/my_themes.dart';
import 'package:rufcc/src/bindings/signals/signals.dart' as rust;
import 'package:rufcc/screens/widgets/container_rufcc.dart';

class SettingsThemeWidget extends StatelessWidget {
  const SettingsThemeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkSystem =
        SchedulerBinding.instance.platformDispatcher.platformBrightness ==
        Brightness.dark;

    return StreamBuilder(
      stream: rust.AppThemeSignal.rustSignalStream,
      builder: (context, snapshot) {
        final themeSignal =
            snapshot.data?.message ??
            rust.AppThemeSignal.latestRustSignal?.message;

        final currentMode = themeSignal?.mode ?? rust.ThemeMode.system;
        final currentSeedColor = themeSignal != null
            ? Color(themeSignal.accentColor)
            : Colors.blue;

        void onChangeDropdownMenu(rust.ThemeMode? value) {
          if (value == null) return;
          rust.SetAppTheme(
            mode: value,
            accentColor: currentSeedColor.toARGB32(),
          ).sendSignalToRust();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            ContainerRufcc(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SelectableText(
                    'Select theme',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  DropdownMenu<rust.ThemeMode>(
                    width: 200,
                    inputDecorationTheme: InputDecorationTheme(
                      constraints: const BoxConstraints.tightFor(height: 45),
                      border: OutlineInputBorder(
                        borderRadius: globaBorderRadiuscircular,
                      ),
                    ),
                    enableSearch: false,
                    requestFocusOnTap: false,
                    initialSelection: currentMode,
                    onSelected: onChangeDropdownMenu,
                    dropdownMenuEntries: <DropdownMenuEntry<rust.ThemeMode>>[
                      DropdownMenuEntry(
                        value: rust.ThemeMode.system,
                        label: 'System (${isDarkSystem ? "Dark" : "Light"})',
                      ),
                      const DropdownMenuEntry(
                        value: rust.ThemeMode.light,
                        label: 'Light',
                      ),
                      const DropdownMenuEntry(
                        value: rust.ThemeMode.dark,
                        label: 'Dark',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ContainerRufcc(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SelectableText(
                    'Accent color',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  DropdownMenu<Color>(
                    width: 200,
                    inputDecorationTheme: InputDecorationTheme(
                      constraints: const BoxConstraints.tightFor(height: 45),
                      border: OutlineInputBorder(
                        borderRadius: globaBorderRadiuscircular,
                      ),
                    ),
                    enableSearch: false,
                    requestFocusOnTap: false,
                    initialSelection: Colors.primaries.firstWhere(
                      (c) => c.toARGB32() == currentSeedColor.toARGB32(),
                      orElse: () => Colors.blue,
                    ),
                    onSelected: (color) {
                      if (color != null) {
                        rust.SetAppTheme(
                          mode: currentMode,
                          accentColor: color.toARGB32(),
                        ).sendSignalToRust();
                      }
                    },
                    leadingIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: currentSeedColor,
                      ),
                    ),
                    dropdownMenuEntries: Colors.primaries
                        .map(
                          (color) => DropdownMenuEntry<Color>(
                            value: color,
                            label: getColorName(color),
                            leadingIcon: CircleAvatar(
                              radius: 12,
                              backgroundColor: color,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

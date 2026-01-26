import 'package:flutter/material.dart';

final globaBorderRadiuscircular = BorderRadius.circular(8);

String getColorName(Color color) {
  const colorNames = <int, String>{
    0xFFF44336: 'Red',
    0xFFE91E63: 'Pink',
    0xFF9C27B0: 'Purple',
    0xFF673AB7: 'Deep Purple',
    0xFF3F51B5: 'Indigo',
    0xFF2196F3: 'Blue',
    0xFF03A9F4: 'Light Blue',
    0xFF00BCD4: 'Cyan',
    0xFF009688: 'Teal',
    0xFF4CAF50: 'Green',
    0xFF8BC34A: 'Light Green',
    0xFFCDDC39: 'Lime',
    0xFFFFEB3B: 'Yellow',
    0xFFFFC107: 'Amber',
    0xFFFF9800: 'Orange',
    0xFFFF5722: 'Deep Orange',
    0xFF795548: 'Brown',
    0xFF9E9E9E: 'Grey',
    0xFF607D8B: 'Blue Grey',
  };
  return colorNames[color.value] ?? 'Color';
}

import 'package:flutter/material.dart';

final globaBorderRadiuscircular = BorderRadius.circular(16);

String getColorName(Color color) {
  const Map<String, Color> colorStringToColor = {
    'Amber': Colors.amber,
    'AmberAccent': Colors.amberAccent,
    'Black': Colors.black,
    'Black12': Colors.black12,
    'Black26': Colors.black26,
    'Black38': Colors.black38,
    'Black45': Colors.black45,
    'Black54': Colors.black54,
    'Black87': Colors.black87,
    'Blue': Colors.blue,
    'BlueAccent': Colors.blueAccent,
    'BlueGrey': Colors.blueGrey,
    'Brown': Colors.brown,
    'Cyan': Colors.cyan,
    'CyanAccent': Colors.cyanAccent,
    'DeepOrange': Colors.deepOrange,
    'DeepOrangeAccent': Colors.deepOrangeAccent,
    'DeepPurple': Colors.deepPurple,
    'DeepPurpleAccent': Colors.deepPurpleAccent,
    'Green': Colors.green,
    'GreenAccent': Colors.greenAccent,
    'Grey': Colors.grey,
    'Indigo': Colors.indigo,
    'IndigoAccent': Colors.indigoAccent,
    'LightBlue': Colors.lightBlue,
    'LightBlueAccent': Colors.lightBlueAccent,
    'LightGreen': Colors.lightGreen,
    'LightGreenAccent': Colors.lightGreenAccent,
    'Lime': Colors.lime,
    'LimeAccent': Colors.limeAccent,
    'Orange': Colors.orange,
    'OrangeAccent': Colors.orangeAccent,
    'Pink': Colors.pink,
    'PinkAccent': Colors.pinkAccent,
    'Purple': Colors.purple,
    'PurpleAccent': Colors.purpleAccent,
    'Red': Colors.red,
    'RedAccent': Colors.redAccent,
    'Teal': Colors.teal,
    'TealAccent': Colors.tealAccent,
    'Transparent': Colors.transparent,
    'White': Colors.white,
    'White10': Colors.white10,
    'White12': Colors.white12,
    'White24': Colors.white24,
    'White30': Colors.white30,
    'White38': Colors.white38,
    'White54': Colors.white54,
    'White60': Colors.white60,
    'White70': Colors.white70,
    'Yellow': Colors.yellow,
    'YellowAccent': Colors.yellowAccent,
  };
  return colorStringToColor.entries
      .firstWhere((element) => element.value == color)
      .key;
}

// String getColorName(Color color) {
//   const colorNames = <int, String>{
//     0xFFF44336: 'Red',
//     0xFFE91E63: 'Pink',
//     0xFF9C27B0: 'Purple',
//     0xFF673AB7: 'Deep Purple',
//     0xFF3F51B5: 'Indigo',
//     0xFF2196F3: 'Blue',
//     0xFF03A9F4: 'Light Blue',
//     0xFF00BCD4: 'Cyan',
//     0xFF009688: 'Teal',
//     0xFF4CAF50: 'Green',
//     0xFF8BC34A: 'Light Green',
//     0xFFCDDC39: 'Lime',
//     0xFFFFEB3B: 'Yellow',
//     0xFFFFC107: 'Amber',
//     0xFFFF9800: 'Orange',
//     0xFFFF5722: 'Deep Orange',
//     0xFF795548: 'Brown',
//     0xFF9E9E9E: 'Grey',
//     0xFF607D8B: 'Blue Grey',
//   };
//   return colorNames[color.value] ?? 'Color';
// }

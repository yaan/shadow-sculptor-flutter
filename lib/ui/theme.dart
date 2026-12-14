import 'package:material_ui/material_ui.dart';

class Workshop {
  static const Color lantern = Color(0xFFFFB74D);
  static const Color lanternDeep = Color(0xFFFF8F00);
  static const Color night = Color(0xFF1A120B);
  static const Color walnut = Color(0xFF3E2716);
  static const Color walnutLight = Color(0xFF5A3A22);
  static const Color brass = Color(0xFFC9A24A);
  static const Color brassDark = Color(0xFF7A5F23);
  static const Color chalk = Color(0xFFF5F0E1);
  static const Color plaster = Color(0xFFE8CFA6);
  static const Color shadow = Color(0xFF1A120B);
  static const Color selectionGreen = Color(0xFF388E3C);
}

ThemeData shadowSculptorTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Workshop.night,
    colorScheme: const ColorScheme.dark(
      primary: Workshop.brass,
      onPrimary: Workshop.night,
      surface: Workshop.walnut,
      onSurface: Workshop.chalk,
    ),
  );
}

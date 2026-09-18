import 'package:flutter/material.dart';

class ThemeController {
  ThemeMode themeMode = ThemeMode.system;
  Color defaultColor = Colors.blue;

  void toggleTheme() {
    if (themeMode == ThemeMode.dark) {
      themeMode = ThemeMode.light;
    } else {
      themeMode = ThemeMode.dark;
    }
  }

  void setColor(Color color) {
    defaultColor = color;
  }
}

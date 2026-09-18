import 'package:flutter/material.dart';
import 'course_controller.dart';
import 'home_page.dart';
import 'language_controller.dart';
import 'theme_controller.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController themeController = ThemeController();
  final LanguageController languageController = LanguageController();
  final CourseController courseController = CourseController();

  void _toggleTheme() {
    setState(() {
      themeController.toggleTheme();
    });
  }

  void _toggleLanguage() {
    setState(() {
      languageController.toggleLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: themeController.themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: themeController.defaultColor),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeController.defaultColor,
          brightness: Brightness.dark,
        ),
      ),
      home: HomePage(
        courseController: courseController,
        languageController: languageController,
        onToggleTheme: _toggleTheme,
        onToggleLanguage: _toggleLanguage,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
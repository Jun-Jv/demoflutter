import 'package:flutter/material.dart';

import 'add_course_page.dart';
import 'course_controller.dart';
import 'language_controller.dart';
import 'timetable_page.dart';

class HomePage extends StatelessWidget {
  final CourseController courseController;
  final LanguageController languageController;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  const HomePage({
    super.key,
    required this.courseController,
    required this.languageController,
    required this.onToggleTheme,
    required this.onToggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final t = languageController.translate;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        if (isWide) {
          return Scaffold(
            appBar: AppBar(
              title: Text(t('schedule')),
              actions: [
                IconButton(
                  icon: const Icon(Icons.brightness_6),
                  onPressed: onToggleTheme,
                ),
                IconButton(
                  icon: const Icon(Icons.language),
                  onPressed: onToggleLanguage,
                ),
              ],
            ),
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 420,
                  child: AddCoursePage(
                    courseController: courseController,
                    languageController: languageController,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: TimetablePage(
                    courseController: courseController,
                    languageController: languageController,
                  ),
                ),
              ],
            ),
          );
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(t('schedule')),
              actions: [
                IconButton(
                  icon: const Icon(Icons.brightness_6),
                  onPressed: onToggleTheme,
                ),
                IconButton(
                  icon: const Icon(Icons.language),
                  onPressed: onToggleLanguage,
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: t('tab_add_course')),
                  Tab(text: t('tab_timetable')),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                AddCoursePage(
                  courseController: courseController,
                  languageController: languageController,
                ),
                TimetablePage(
                  courseController: courseController,
                  languageController: languageController,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

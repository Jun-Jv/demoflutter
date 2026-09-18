import 'dart:math';

import 'package:flutter/material.dart';

import 'course.dart';
import 'course_controller.dart';
import 'language_controller.dart';
import 'session.dart';

const _dayOrder = [2, 3, 4, 5, 6, 7, 1];
const _labelWidth = 38.0;
const _headerHeight = 36.0;

class TimetablePage extends StatelessWidget {
  final CourseController courseController;
  final LanguageController languageController;

  const TimetablePage({
    super.key,
    required this.courseController,
    required this.languageController,
  });

  Set<Session> _findConflicts(List<Course> courses) {
    final conflicts = <Session>{};
    for (var i = 0; i < courses.length; i++) {
      for (var j = i + 1; j < courses.length; j++) {
        for (final s1 in courses[i].sessions) {
          for (final s2 in courses[j].sessions) {
            if (s1.overlaps(s2)) conflicts.addAll([s1, s2]);
          }
        }
      }
    }
    return conflicts;
  }

  void _showDetails(
      BuildContext context,
      Course course,
      Session s,
      bool conflict,
      ) {
    final t = languageController.translate;
    final cs = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          conflict ? Icons.warning_amber_rounded : Icons.info_outline,
          color: conflict ? cs.error : cs.primary,
        ),
        title: Text(course.courseName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, value) in [
              (t('course_code'), '${course.courseId}'),
              (t('course_name'), course.courseName),
              (t('day'), t('day_${s.day}')),
              (t('period'), '${s.periodStart}-${s.periodEnd}'),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(child: Text(value)),
                  ],
                ),
              ),
            if (conflict)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t('conflict_legend'),
                  style: TextStyle(
                    color: cs.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('confirm')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = languageController.translate;
    return AnimatedBuilder(
      animation: courseController,
      builder: (context, _) {
        final courses = courseController.courses;
        final sessions = courses.expand((c) => c.sessions).toList();
        final conflicts = _findConflicts(courses);
        final colorMap = courseController.getCourseColors();

        final maxPeriod = sessions.fold(15, (m, s) => max(m, s.periodEnd));
        final cs = Theme.of(context).colorScheme;
        final divider = Theme.of(context).dividerColor.withValues(alpha: 0.35);
        const headerBgColor = Color(0xFFDEDFE4);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 28, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (conflicts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: cs.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        t('conflict_legend'),
                        style: TextStyle(
                          color: cs.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final totalWidth = constraints.maxWidth;
                    final cellWidth =
                        (totalWidth - _labelWidth) / _dayOrder.length;
                    final cellHeight = max(
                      30.0,
                      (constraints.maxHeight - _headerHeight - 2) / maxPeriod,
                    );
                    final gridHeight = maxPeriod * cellHeight;

                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: divider),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: _headerHeight,
                            child: Row(
                              children: [
                                Container(
                                  width: _labelWidth,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: headerBgColor,
                                    border: Border(
                                      right: BorderSide(color: divider),
                                    ),
                                  ),
                                ),
                                for (var i = 0; i < _dayOrder.length; i++)
                                  Expanded(
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: headerBgColor,
                                        border: Border(
                                          right: i == _dayOrder.length - 1
                                              ? BorderSide.none
                                              : BorderSide(color: divider),
                                        ),
                                      ),
                                      child: Text(
                                        t('day_${_dayOrder[i]}'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Divider(height: 1, color: divider),
                          Expanded(
                            child: SingleChildScrollView(
                              child: SizedBox(
                                width: totalWidth,
                                height: gridHeight,
                                child: Stack(
                                  children: [
                                    CustomPaint(
                                      size: Size(totalWidth, gridHeight),
                                      painter: _GridPainter(
                                        rows: maxPeriod,
                                        cellHeight: cellHeight,
                                        cellWidth: cellWidth,
                                        color: divider,
                                      ),
                                    ),
                                    for (var p = 1; p <= maxPeriod; p++)
                                      Positioned(
                                        left: 0,
                                        top: (p - 1) * cellHeight,
                                        width: _labelWidth,
                                        height: cellHeight,
                                        child: Center(
                                          child: Text(
                                            '$p',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .hintColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    for (final course in courses)
                                      for (final s in course.sessions)
                                        _sessionCell(
                                          context,
                                          course,
                                          s,
                                          conflicts.contains(s),
                                          colorMap[course.courseId] ??
                                              cs.primary,
                                          cellWidth,
                                          cellHeight,
                                        ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sessionCell(
      BuildContext context,
      Course course,
      Session s,
      bool conflict,
      Color baseColor,
      double cellWidth,
      double cellHeight,
      ) {
    final cs = Theme.of(context).colorScheme;
    final t = languageController.translate;

    final bgColor = conflict
        ? cs.errorContainer
        : baseColor.withValues(alpha: 0.85);

    final surfaceColor = cs.surface;
    final effectiveBg = Color.alphaBlend(bgColor, surfaceColor);

    final brightness = ThemeData.estimateBrightnessForColor(effectiveBg);

    final fgColor = conflict
        ? cs.onErrorContainer
        : (brightness == Brightness.dark ? Colors.white : Colors.black87);

    final fgColorSecondary = fgColor.withValues(alpha: 0.75);

    return Positioned(
      left: _labelWidth + _dayOrder.indexOf(s.day) * cellWidth,
      top: (s.periodStart - 1) * cellHeight,
      width: cellWidth,
      height: (s.periodEnd - s.periodStart + 1) * cellHeight,
      child: GestureDetector(
        onTap: () => _showDetails(context, course, s, conflict),
        child: Container(
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6),
            border: conflict ? Border.all(color: cs.error, width: 1.5) : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                course.courseName,
                style: TextStyle(
                  fontSize: 11,
                  color: fgColor,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 1),
              Text(
                '${t('period')} ${s.periodStart}->${s.periodEnd}',
                style: TextStyle(
                  fontSize: 9.5,
                  color: fgColorSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.rows,
    required this.cellHeight,
    required this.cellWidth,
    required this.color,
  });

  final int rows;
  final double cellHeight;
  final double cellWidth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    for (var r = 1; r <= rows; r++) {
      canvas.drawLine(
        Offset(0, r * cellHeight),
        Offset(size.width, r * cellHeight),
        paint,
      );
    }
    for (var c = 0; c <= _dayOrder.length; c++) {
      final x = _labelWidth + c * cellWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.rows != rows ||
          old.cellHeight != cellHeight ||
          old.cellWidth != cellWidth ||
          old.color != color;
}
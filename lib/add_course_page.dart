import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import 'course.dart';
import 'course_controller.dart';
import 'language_controller.dart';
import 'session.dart';

class AddCoursePage extends StatefulWidget {
  final CourseController courseController;
  final LanguageController languageController;

  const AddCoursePage({
    super.key,
    required this.courseController,
    required this.languageController,
  });

  @override
  State<AddCoursePage> createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  int _day = 2;

  CourseController get _courses => widget.courseController;

  String _t(String key) => widget.languageController.translate(key);

  @override
  void dispose() {
    for (final c in [_code, _name, _start, _end]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _numValidator(String? v) {
    if (v == null || v.trim().isEmpty) return _t('required');
    if (int.tryParse(v) == null) return _t('must_be_number');
    return null;
  }

  String? _requiredValidator(String? v) =>
      (v == null || v.trim().isEmpty) ? _t('required') : null;

  void _onCodeChanged(String code) {
    final id = int.tryParse(code);
    if (id == null) return;
    final existing = _courses.courses
        .where((c) => c.courseId == id)
        .firstOrNull;
    if (existing != null) _name.text = existing.courseName;
  }

  void _addEntry() {
    if (!_formKey.currentState!.validate()) return;

    late final Session session;
    try {
      session = Session(
        day: _day,
        periodStart: int.parse(_start.text),
        periodEnd: int.parse(_end.text),
      );
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message.toString())));
      return;
    }

    if (_courses.hasSessionConflict(session)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_t('conflict_error'))));
      return;
    }

    setState(() {
      final id = int.parse(_code.text);
      final existing = _courses.courses
          .where((c) => c.courseId == id)
          .firstOrNull;
      if (existing != null) {
        _courses.addSessionToCourse(existing, session);
      } else {
        final course = Course(courseId: id, courseName: _name.text.trim());
        course.addSession(session);
        _courses.addCourse(course);
      }
      _start.clear();
      _end.clear();
    });
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_t('clear_all_title')),
        content: Text(_t('clear_all_message')),
        actions: [
          for (final (label, result) in [
            (_t('cancel'), false),
            (_t('confirm'), true),
          ])
            TextButton(
              onPressed: () => Navigator.pop(context, result),
              child: Text(label),
            ),
        ],
      ),
    );
    if (confirmed == true) setState(() => _courses.clearAll());
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final colorMap = _courses.getCourseColors();
    final rows = [
      for (final c in _courses.courses)
        for (final s in c.sessions) (c, s),
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _addEntry,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(t('add_course')),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _courses.courses.isEmpty ? null : _confirmClearAll,
                  icon: const Icon(Icons.delete_sweep, size: 18),
                  label: Text(t('clear_all')),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _code,
                    decoration: InputDecoration(
                      labelText: t('course_code'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: _onCodeChanged,
                    validator: _numValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: t('course_name'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _day,
                    decoration: InputDecoration(
                      labelText: t('day'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                    items: [
                      for (var d = 1; d <= 7; d++)
                        DropdownMenuItem(value: d, child: Text(t('day_$d'))),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _day = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _start,
                          decoration: InputDecoration(
                            labelText: t('period_start'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          validator: _numValidator,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _end,
                          decoration: InputDecoration(
                            labelText: t('period_end'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          validator: _numValidator,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 28),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(
                        t('no_courses'),
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    )
                  : ListView.separated(
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final (course, session) = rows[index];
                        final color =
                            colorMap[course.courseId] ??
                            Theme.of(context).colorScheme.primary;
                        return Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(context).dividerColor
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            leading: Container(
                              width: 10,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            title: Text(
                              course.courseName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${course.courseId} · ${t('day_${session.day}')} · ${t('period')} ${session.periodStart}-${session.periodEnd}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => setState(
                                () => _courses.removeSessionFromCourse(
                                  course,
                                  session,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

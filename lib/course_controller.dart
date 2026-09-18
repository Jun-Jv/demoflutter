import 'package:flutter/material.dart';

import 'course.dart';
import 'session.dart';

class CourseController extends ChangeNotifier {
  final List<Course> courses = [];

  static const List<Color> _palette = [
    Color(0xFF5B9BD5),
    Color(0xFF70AD47),
    Color(0xFFED7D31),
    Color(0xFF8064A2),
    Color(0xFF4BACC6),
    Color(0xFFF15A60),
    Color(0xFFFFB300),
    Color(0xFF26A69A),
    Color(0xFFAB47BC),
    Color(0xFF5C6BC0),
  ];

  void addCourse(Course course) {
    if (courses.any((c) => c.courseId == course.courseId)) {
      throw ArgumentError('courseId ${course.courseId} đã tồn tại');
    }
    courses.add(course);
    notifyListeners();
  }

  void removeCourse(Course course) {
    courses.remove(course);
    notifyListeners();
  }

  void addSessionToCourse(Course course, Session session) {
    course.addSession(session);
    notifyListeners();
  }

  void removeSessionFromCourse(Course course, Session session) {
    course.removeSession(session);
    if (course.sessions.isEmpty) {
      courses.remove(course);
    }
    notifyListeners();
  }

  void clearAll() {
    courses.clear();
    notifyListeners();
  }

  bool hasSessionConflict(Session session) {
    for (final course in courses) {
      for (final s in course.sessions) {
        if (s.overlaps(session)) return true;
      }
    }
    return false;
  }

  Map<int, Color> getCourseColors() {
    final Map<int, Color> courseColors = {};
    for (var i = 0; i < courses.length; i++) {
      courseColors[courses[i].courseId] = _palette[i % _palette.length];
    }
    return courseColors;
  }
}
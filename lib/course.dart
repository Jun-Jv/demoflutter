import 'package:demo/session.dart';

class Course {
  final int courseId;
  final String courseName;
  final List<Session> sessions = [];

  Course({
    required this.courseId,
    required this.courseName,
  });

  void addSession(Session session) {
    sessions.add(session);
  }

  void removeSession(Session session) {
    sessions.remove(session);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Course &&
          runtimeType == other.runtimeType &&
          courseId == other.courseId &&
          courseName == other.courseName;

  @override
  int get hashCode => Object.hash(courseId, courseName);
}

class LanguageController {
  String currentLanguage = 'vi';

  final Map<String, Map<String, String>> _translations = {
    'vi': {
      'add_course': 'Thêm môn học',
      'delete_course': 'Xóa môn học',
      'confirm': 'Xác nhận',
      'cancel': 'Hủy',
      'schedule': 'Thời khóa biểu',
      'tab_add_course': 'Thêm môn',
      'tab_timetable': 'Thời khóa biểu',
      'course_code': 'Mã môn học',
      'course_name': 'Tên môn học',
      'day': 'Thứ',
      'period': 'Tiết',
      'period_start': 'Tiết bắt đầu',
      'period_end': 'Tiết kết thúc',
      'no_courses': 'Chưa có môn học nào',
      'required': 'Bắt buộc',
      'must_be_number': 'Phải là số',
      'clear_all': 'Xóa hết',
      'edit': 'Chỉnh sửa',
      'editing_hint': 'Chạm vào một dòng để chỉnh sửa',
      'clear_all_title': 'Xóa hết môn học?',
      'clear_all_message':
      'Toàn bộ môn học đã nhập sẽ bị xóa. Hành động này không thể hoàn tác.',
      'day_1': 'Chủ nhật',
      'day_2': 'Thứ 2',
      'day_3': 'Thứ 3',
      'day_4': 'Thứ 4',
      'day_5': 'Thứ 5',
      'day_6': 'Thứ 6',
      'day_7': 'Thứ 7',
      'conflict_legend': 'Ô đỏ: trùng lịch',
      'conflict_error': 'Trùng lịch với một buổi học đã có',
    },
    'en': {
      'add_course': 'Add course',
      'delete_course': 'Delete course',
      'confirm': 'Confirm',
      'cancel': 'Cancel',
      'schedule': 'Schedule',
      'tab_add_course': 'Add course',
      'tab_timetable': 'Timetable',
      'course_code': 'Course code',
      'course_name': 'Course name',
      'day': 'Day',
      'period': 'Period',
      'period_start': 'Start period',
      'period_end': 'End period',
      'no_courses': 'No courses yet',
      'required': 'Required',
      'must_be_number': 'Must be a number',
      'clear_all': 'Clear all',
      'edit': 'Edit',
      'editing_hint': 'Tap a row to edit it',
      'clear_all_title': 'Clear all courses?',
      'clear_all_message':
      'All entered courses will be removed. This cannot be undone.',
      'day_1': 'Sun',
      'day_2': 'Mon',
      'day_3': 'Tue',
      'day_4': 'Wed',
      'day_5': 'Thu',
      'day_6': 'Fri',
      'day_7': 'Sat',
      'conflict_legend': 'Red cell: schedule conflict',
      'conflict_error': 'This overlaps with an existing session',
    },
  };

  void toggleLanguage() {
    if (currentLanguage == 'vi') {
      currentLanguage = 'en';
    } else {
      currentLanguage = 'vi';
    }
  }

  String translate(String key) {
    final language = _translations[currentLanguage];
    if (language != null) {
      final translation = language[key];
      if (translation != null) {
        return translation;
      }
    }
    return key;
  }
}
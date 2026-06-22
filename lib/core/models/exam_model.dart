/// Represents a single exam assigned to a student.
class ExamModel {
  final String subject;
  final String professorName;
  final DateTime dateTime;
  final bool isActive;
  final bool faceTrackingOn;

  const ExamModel({
    required this.subject,
    required this.professorName,
    required this.dateTime,
    required this.isActive,
    required this.faceTrackingOn,
  });

  String get formattedDate {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  String get formattedTime {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'pm' : 'am';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute$period';
  }

  String get examStatus => isActive ? 'Active' : 'Inactive';
  String get faceTrackingStatus => faceTrackingOn ? 'ON' : 'OFF';
}

/// Mock exam data used for UI demonstration.
class MockExamData {
  MockExamData._();

  static final ExamModel currentExam = ExamModel(
    subject: 'Introduction to Programming',
    professorName: 'Prof.Ethan Carter',
    dateTime: DateTime(2026, 1, 6, 12, 0),
    isActive: true,
    faceTrackingOn: false,
  );
}

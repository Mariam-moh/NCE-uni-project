/// Represents a logged-in student.
class StudentModel {
  final String fullName;
  final String nationalId;

  const StudentModel({
    required this.fullName,
    required this.nationalId,
  });

  /// Returns the first name only.
  String get firstName => fullName.split(' ').first;
}

/// Mock student data used for UI demonstration.
class MockStudentData {
  MockStudentData._();

  static const StudentModel currentStudent = StudentModel(
    fullName: 'Lara Grace Bennett',
    nationalId: '30412501400559',
  );
}

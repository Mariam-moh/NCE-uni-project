/// The three exam types available in the Dean's reporting flow.
enum ExamType {
  quiz,
  midterm,
  finalExam;

  String get label {
    switch (this) {
      case ExamType.quiz:
        return 'Quiz';
      case ExamType.midterm:
        return 'Midterm Exam';
      case ExamType.finalExam:
        return 'Final Exam';
    }
  }
}

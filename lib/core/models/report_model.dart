/// A single warning event for a suspicious student.
class WarningDetailModel {
  final int warningNumber;
  final DateTime time;
  final String reason;

  const WarningDetailModel({
    required this.warningNumber,
    required this.time,
    required this.reason,
  });

  String get formattedTime {
    final h = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

/// A student record shown in the report lists.
class ReportStudentModel {
  final String id;
  final String name;
  final double grade;
  final List<WarningDetailModel> warnings;

  const ReportStudentModel({
    required this.id,
    required this.name,
    required this.grade,
    this.warnings = const [],
  });

  int get warningCount => warnings.length;
  bool get isSuspicious => warnings.isNotEmpty;
}

/// Full exam report summary shown on the Report Overview screen.
class ExamReportModel {
  final String examTitle;
  final DateTime examDate;
  final DateTime startTime;
  final DateTime endTime;
  final List<ReportStudentModel> students;

  const ExamReportModel({
    required this.examTitle,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.students,
  });

  List<ReportStudentModel> get totalStudents => students;
  List<ReportStudentModel> get normalStudents =>
      students.where((s) => !s.isSuspicious).toList();
  List<ReportStudentModel> get suspiciousStudents =>
      students.where((s) => s.isSuspicious).toList();

  String get formattedDate {
    const months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December',
    ];
    return '${months[examDate.month - 1]} ${examDate.day}, ${examDate.year}';
  }

  String _fmtTime(DateTime t) {
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  String get durationString =>
      '${_fmtTime(startTime)}  →  ${_fmtTime(endTime)}';
}

/// ── Mock Data ────────────────────────────────────────────────────────────
class MockReportData {
  MockReportData._();

  static final ExamReportModel report = ExamReportModel(
    examTitle: 'Object Oriented Programming',
    examDate: DateTime(2025, 12, 6),
    startTime: DateTime(2025, 12, 6, 10, 0),
    endTime: DateTime(2025, 12, 6, 12, 0),
    students: _buildStudents(),
  );

  static List<ReportStudentModel> _buildStudents() {
    // 61 normal students
    final normal = List.generate(61, (i) {
      final idx = i + 1;
      return ReportStudentModel(
        id: '202${(10000 + idx).toString()}',
        name: _normalNames[i % _normalNames.length],
        grade: 6.0 + (idx % 5) * 0.8,
      );
    });

    // 9 suspicious students
    final suspicious = [
      ReportStudentModel(
        id: '20230001',
        name: 'Ali Mohamed Ahmed',
        grade: 4.0,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,12), reason: 'Head turned left'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,10,25), reason: 'Face not detected'),
          WarningDetailModel(warningNumber: 3, time: DateTime(2025,12,6,10,40), reason: 'Looking away from screen'),
          WarningDetailModel(warningNumber: 4, time: DateTime(2025,12,6,11,05), reason: 'Multiple faces detected'),
        ],
      ),
      ReportStudentModel(
        id: '20230002',
        name: 'Ali Hatem Ahmed',
        grade: 5.0,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,17), reason: 'Head turned right'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,10,38), reason: 'Eyes looking down'),
          WarningDetailModel(warningNumber: 3, time: DateTime(2025,12,6,11,02), reason: 'Face not detected'),
        ],
      ),
      ReportStudentModel(
        id: '20230003',
        name: 'Yara Osama Tamer',
        grade: 6.5,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,19), reason: 'Head moved up'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,10,55), reason: 'Looking away from screen'),
        ],
      ),
      ReportStudentModel(
        id: '20230004',
        name: 'Gamal Osama Mohamed',
        grade: 7.0,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,23), reason: 'Face not detected'),
        ],
      ),
      ReportStudentModel(
        id: '20230005',
        name: 'Nour Ahmed Samir',
        grade: 5.5,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,30), reason: 'Head turned left'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,11,10), reason: 'Multiple faces detected'),
        ],
      ),
      ReportStudentModel(
        id: '20230006',
        name: 'Mona Khaled Hassan',
        grade: 4.5,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,35), reason: 'Eyes looking down'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,10,50), reason: 'Head turned right'),
          WarningDetailModel(warningNumber: 3, time: DateTime(2025,12,6,11,15), reason: 'Face not detected'),
        ],
      ),
      ReportStudentModel(
        id: '20230007',
        name: 'Rania Tarek Fawzy',
        grade: 6.0,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,42), reason: 'Looking away from screen'),
        ],
      ),
      ReportStudentModel(
        id: '20230008',
        name: 'Omar Sherif Nabil',
        grade: 3.5,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,48), reason: 'Multiple faces detected'),
          WarningDetailModel(warningNumber: 2, time: DateTime(2025,12,6,11,20), reason: 'Head turned left'),
        ],
      ),
      ReportStudentModel(
        id: '20230009',
        name: 'Hana Wael Ibrahim',
        grade: 5.0,
        warnings: [
          WarningDetailModel(warningNumber: 1, time: DateTime(2025,12,6,10,58), reason: 'Face not detected'),
        ],
      ),
    ];

    return [...normal, ...suspicious];
  }

  static const List<String> _normalNames = [
    'Ahmed Hassan Ali','Sara Mohamed Karim','Khaled Ibrahim Saad',
    'Fatima Nour El-Din','Mohamed Yasser Adel','Dina Tamer Zaki',
    'Amr Walid Fouad','Lara Grace Bennett','Hassan Samer Reda',
    'Noha Badr Hamdy','Tarek Samir Helmy','Iman Ashraf Lotfy',
    'Kareem Adel Mansour','Reem Hossam Fathy','Samy Essam Nour',
    'Heba Magdy Soliman','Wael Nasser Gohar','Maha Ramzy Attia',
    'Essam Fathy Kamal','Nadia Sherif Habib','Ziad Omar Farag',
    'Dalia Adel Shawky','Mahmoud Ihab Rizk','Aya Kamel Saeed',
  ];
}

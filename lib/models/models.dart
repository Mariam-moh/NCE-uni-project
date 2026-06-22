// lib/models/models.dart
//
// All models are plain Dart classes with manual JSON serialization.
// EnvelopeInterceptor in dio_client.dart unwraps { success, data }
// before these factories ever see the JSON.

import '../core/constants/user_role.dart';

export '../core/constants/user_role.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ENUMS
// ─────────────────────────────────────────────────────────────────────────────

enum ApiExamType { quiz, midterm, final_ }

extension ApiExamTypeX on ApiExamType {
  String get value => switch (this) {
        ApiExamType.quiz    => 'QUIZ',
        ApiExamType.midterm => 'MIDTERM',
        ApiExamType.final_  => 'FINAL',
      };
  static ApiExamType fromString(String v) => switch (v.toUpperCase()) {
        'QUIZ'  => ApiExamType.quiz,
        'FINAL' => ApiExamType.final_,
        _       => ApiExamType.midterm,
      };
}

enum SessionStatus { active, completed, terminated }

extension SessionStatusX on SessionStatus {
  String get value => name.toUpperCase();
  static SessionStatus fromString(String v) => SessionStatus.values.firstWhere(
        (s) => s.value == v.toUpperCase(),
        orElse: () => SessionStatus.active,
      );
}

enum ScheduleStatus { scheduled, active, ended }

extension ScheduleStatusX on ScheduleStatus {
  String get value => switch (this) {
        ScheduleStatus.scheduled => 'SCHEDULED',
        ScheduleStatus.active    => 'ACTIVE',
        ScheduleStatus.ended     => 'ENDED',
      };
  static ScheduleStatus fromString(String v) => switch (v.toUpperCase()) {
        'ACTIVE' => ScheduleStatus.active,
        'ENDED'  => ScheduleStatus.ended,
        _        => ScheduleStatus.scheduled,
      };
}

enum ViolationType {
  noFace,
  tabSwitch,
  multipleFaces,
  headMovement,
  lookingLeft,
  lookingRight,
  lookingDown,
  cameraOff,
}

extension ViolationTypeX on ViolationType {
  String get value => switch (this) {
        ViolationType.noFace        => 'NO_FACE',
        ViolationType.tabSwitch     => 'TAB_SWITCH',
        ViolationType.multipleFaces => 'MULTIPLE_FACES',
        ViolationType.headMovement  => 'HEAD_MOVEMENT',
        ViolationType.lookingLeft   => 'LOOKING_LEFT',
        ViolationType.lookingRight  => 'LOOKING_RIGHT',
        ViolationType.lookingDown   => 'LOOKING_DOWN',
        ViolationType.cameraOff     => 'CAMERA_OFF',
      };
  static ViolationType fromString(String v) => switch (v.toUpperCase()) {
        'TAB_SWITCH'      => ViolationType.tabSwitch,
        'MULTIPLE_FACES'  => ViolationType.multipleFaces,
        'HEAD_MOVEMENT'   => ViolationType.headMovement,
        'LOOKING_LEFT'    => ViolationType.lookingLeft,
        'LOOKING_RIGHT'   => ViolationType.lookingRight,
        'LOOKING_DOWN'    => ViolationType.lookingDown,
        'CAMERA_OFF'      => ViolationType.cameraOff,
        _                 => ViolationType.noFace,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// AUTH
// ─────────────────────────────────────────────────────────────────────────────

// POST /auth/login  →  { token, refreshToken?, user: {...} }
class LoginResponse {
  final String  token;
  /// Refresh token — present only when the backend issues one.
  /// Null-safe: AuthRepository passes it to saveTokens() which ignores null.
  final String? refreshToken;
  final UserProfile user;

  const LoginResponse({
    required this.token,
    required this.user,
    this.refreshToken,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token:        json['token']        as String,
        refreshToken: json['refreshToken'] as String?,
        user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      );
}

// GET /auth/me  →  { id, nationalId, role, name, photoUrl? }
class UserProfile {
  final int     id;
  final String  nationalId;
  final UserRole role;
  final String? name;
  final String? photoUrl;

  const UserProfile({
    required this.id,
    required this.nationalId,
    required this.role,
    this.name,
    this.photoUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id:         json['id']         as int,
        nationalId: json['nationalId'] as String,
        role:       UserRoleX.fromString(json['role'] as String),
        name:       json['name']       as String?,
        photoUrl:   json['photoUrl']   as String?,
      );

  Map<String, dynamic> toJson() => {
        'id':         id,
        'nationalId': nationalId,
        'role':       role.value,
        if (name     != null) 'name':     name,
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

  UserProfile copyWith({String? name, String? photoUrl}) => UserProfile(
        id:         id,
        nationalId: nationalId,
        role:       role,
        name:       name     ?? this.name,
        photoUrl:   photoUrl ?? this.photoUrl,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// COURSES
// ─────────────────────────────────────────────────────────────────────────────

class Course {
  final int     id;
  final String  name;
  final String? code;
  final String? instructorName;

  const Course({
    required this.id,
    required this.name,
    this.code,
    this.instructorName,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id:             json['id']             as int,
        name:           json['name']           as String,
        code:           json['code']           as String?,
        instructorName: json['instructorName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id':   id,
        'name': name,
        if (code           != null) 'code':           code,
        if (instructorName != null) 'instructorName': instructorName,
      };
}

class CourseExam {
  final int            id;
  final String         title;
  final int            duration;
  final ApiExamType    type;
  final bool           faceTrackingEnabled;
  final ScheduleStatus scheduleStatus;
  final DateTime?      scheduledStart;
  final DateTime?      scheduledEnd;
  final Map<String, dynamic>? course;

  const CourseExam({
    required this.id,
    required this.title,
    required this.duration,
    required this.type,
    required this.faceTrackingEnabled,
    required this.scheduleStatus,
    this.scheduledStart,
    this.scheduledEnd,
    this.course,
  });

  factory CourseExam.fromJson(Map<String, dynamic> json) => CourseExam(
        id:                  json['id']                  as int?    ?? 0,
        title:               json['title']               as String? ?? '',
        duration:            json['duration']            as int?    ?? 0,
        type:                ApiExamTypeX.fromString(json['type'] as String? ?? 'MIDTERM'),
        faceTrackingEnabled: json['faceTrackingEnabled'] as bool?   ?? false,
        scheduleStatus:      ScheduleStatusX.fromString(json['scheduleStatus'] as String? ?? 'SCHEDULED'),
        scheduledStart: json['scheduledStart'] != null
            ? DateTime.parse(json['scheduledStart'] as String)
            : null,
        scheduledEnd: json['scheduledEnd'] != null
            ? DateTime.parse(json['scheduledEnd'] as String)
            : null,
        course: json['course'] as Map<String, dynamic>?,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// EXAMS
// ─────────────────────────────────────────────────────────────────────────────

class Exam {
  final int            id;
  final String         title;
  final int            duration;
  final ApiExamType    type;
  final bool           faceTrackingEnabled;
  final ScheduleStatus scheduleStatus;
  final DateTime?      scheduledStart;
  final DateTime?      scheduledEnd;
  final List<ExamQuestion>    questions;
  final Map<String, dynamic>? course;

  const Exam({
    required this.id,
    required this.title,
    required this.duration,
    required this.type,
    required this.faceTrackingEnabled,
    required this.scheduleStatus,
    this.scheduledStart,
    this.scheduledEnd,
    this.questions = const [],
    this.course,
  });

  int get courseId => course?['id'] as int? ?? 0;

  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        id:                  json['id']                  as int,
        title:               json['title']               as String,
        duration:            json['duration']            as int,
        type:                ApiExamTypeX.fromString(json['type'] as String? ?? 'MIDTERM'),
        faceTrackingEnabled: json['faceTrackingEnabled'] as bool? ?? false,
        scheduleStatus:      ScheduleStatusX.fromString(json['scheduleStatus'] as String? ?? 'SCHEDULED'),
        scheduledStart: json['scheduledStart'] != null
            ? DateTime.parse(json['scheduledStart'] as String)
            : null,
        scheduledEnd: json['scheduledEnd'] != null
            ? DateTime.parse(json['scheduledEnd'] as String)
            : null,
        questions: (json['questions'] as List<dynamic>? ?? [])
            .map((q) => ExamQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
        course: json['course'] as Map<String, dynamic>?,
      );
}

class ExamQuestion {
  final int    id;
  final String text;
  final List<String> options;

  const ExamQuestion({
    required this.id,
    required this.text,
    this.options = const [],
  });

  bool get isMcq => options.isNotEmpty;

  factory ExamQuestion.fromJson(Map<String, dynamic> json) => ExamQuestion(
        id:   json['id']   as int,
        text: json['text'] as String,
        options: (json['options'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}

class AnswerInput {
  final int    questionId;
  final String answer;

  const AnswerInput({required this.questionId, required this.answer});
  Map<String, dynamic> toJson() => {'questionId': questionId, 'answer': answer};
}

// ─────────────────────────────────────────────────────────────────────────────
// EXAM SESSION
// ─────────────────────────────────────────────────────────────────────────────

class ExamSession {
  final int            id;
  final int            examId;
  final int            studentId;
  final SessionStatus  status;
  final int            warningCount;
  final double?        score;
  final double?        grade;
  final String?        aiSessionId;
  final List<ExamQuestion> questions;
  final String?        examTitle;
  final int?           examDuration;
  final bool           faceTrackingEnabled;
  final ScheduleStatus? scheduleStatus;
  final String?        instructorName;
  final DateTime?      startTime;
  final DateTime?      endTime;
  final List<Violation> violations;

  const ExamSession({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.status,
    required this.warningCount,
    this.score,
    this.grade,
    this.aiSessionId,
    this.questions    = const [],
    this.examTitle,
    this.examDuration,
    this.faceTrackingEnabled = false,
    this.scheduleStatus,
    this.instructorName,
    this.startTime,
    this.endTime,
    this.violations   = const [],
  });

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    final exam    = json['exam']    as Map<String, dynamic>?;
    final course  = exam?['course'] as Map<String, dynamic>?;
    final student = json['student'] as Map<String, dynamic>?;

    return ExamSession(
      id:           (json['sessionId'] ?? json['id']) as int,
      examId:       json['examId']   as int? ?? exam?['id'] as int? ?? 0,
      studentId:    json['studentId'] as int? ?? (student?['id'] as num?)?.toInt() ?? 0,
      status:       json['status'] != null
          ? SessionStatusX.fromString(json['status'] as String)
          : SessionStatus.active,
      warningCount: json['warningCount'] as int? ?? 0,
      score:        (json['score']  as num?)?.toDouble(),
      grade:        (json['grade']  as num?)?.toDouble(),
      aiSessionId:  json['aiSessionId'] as String?,
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((q) => ExamQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
      examTitle:          exam?['title']              as String?,
      examDuration:       exam?['duration']           as int?,
      faceTrackingEnabled: exam?['faceTrackingEnabled'] as bool? ?? false,
      scheduleStatus: exam?['scheduleStatus'] != null
          ? ScheduleStatusX.fromString(exam!['scheduleStatus'] as String)
          : null,
      instructorName: course?['instructorName'] as String?,
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'] as String)
          : null,
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      violations: (json['violations'] as List<dynamic>? ?? [])
          .map((v) => Violation.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SubmitResult {
  final int    sessionId;
  final double score;
  final int    correctCount;
  final int    totalQuestions;

  const SubmitResult({
    required this.sessionId,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
  });

  int get correctAnswers => correctCount;

  factory SubmitResult.fromJson(Map<String, dynamic> json) => SubmitResult(
        sessionId:      json['sessionId']      as int?  ?? 0,
        score:          (json['score']          as num).toDouble(),
        correctCount:   json['correctCount']   as int? ?? 0,
        totalQuestions: json['totalQuestions'] as int? ?? 0,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// VIOLATIONS
// ─────────────────────────────────────────────────────────────────────────────

class Violation {
  final int           id;
  final ViolationType type;
  final String?       evidenceUrl;
  final DateTime      createdAt;

  const Violation({
    required this.id,
    required this.type,
    this.evidenceUrl,
    required this.createdAt,
  });

  factory Violation.fromJson(Map<String, dynamic> json) => Violation(
        id:          json['id']   as int,
        type:        ViolationTypeX.fromString(json['type'] as String),
        evidenceUrl: json['evidenceUrl'] as String?,
        createdAt:   DateTime.parse(
          (json['timestamp'] ?? json['createdAt']) as String,
        ),
      );
}

class ViolationResponse {
  final int            warningCount;
  final SessionStatus  sessionStatus;
  final ViolationType? violationType;

  const ViolationResponse({
    required this.warningCount,
    required this.sessionStatus,
    this.violationType,
  });

  // POST /exam/analyze/:sessionId response shape (after EnvelopeInterceptor):
  //   { warnings: int, terminated: bool, violation_type: String? }
  factory ViolationResponse.fromJson(Map<String, dynamic> json) {
    final rawCount = json['warnings'] ?? json['warningCount'];
    final terminated = json['terminated'];
    final rawStatus = terminated is bool
        ? (terminated ? 'TERMINATED' : (json['status'] as String? ?? 'ACTIVE'))
        : (json['status'] as String? ?? 'ACTIVE');
    final rawType = json['violation_type'] ?? json['violationType'];
    final violationType = rawType != null
        ? ViolationTypeX.fromString(rawType as String)
        : null;
    return ViolationResponse(
      warningCount:  (rawCount as num?)?.toInt() ?? 0,
      sessionStatus: SessionStatusX.fromString(rawStatus),
      violationType: violationType,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MONITOR
// ─────────────────────────────────────────────────────────────────────────────

class ActiveSession {
  final int            sessionId;
  final int            examId;
  final String         examTitle;
  final int            studentId;
  final String?        studentName;
  final int            warningCount;
  final SessionStatus? status;

  int get id => sessionId;

  const ActiveSession({
    required this.sessionId,
    required this.examId,
    required this.examTitle,
    required this.studentId,
    this.studentName,
    required this.warningCount,
    this.status,
  });

  factory ActiveSession.fromJson(Map<String, dynamic> json) {
    final exam    = json['exam']    as Map<String, dynamic>?;
    final student = json['student'] as Map<String, dynamic>?;
    return ActiveSession(
      sessionId:    json['id']          as int,
      examId:       exam?['id']         as int? ?? json['examId']    as int? ?? 0,
      examTitle:    exam?['title']      as String? ?? '',
      studentId:    student?['id']      as int? ?? json['studentId'] as int? ?? 0,
      studentName:  student?['name']    as String? ?? student?['nationalId'] as String?,
      warningCount: json['warningCount'] as int? ?? 0,
      status: json['status'] != null
          ? SessionStatusX.fromString(json['status'] as String)
          : null,
    );
  }
}

class ExamReport {
  final int    examId;
  final String examTitle;
  final String examType;
  final bool   faceTrackingEnabled;
  final String scheduleStatus;
  final Map<String, dynamic>? course;
  final List<ActiveSession>   sessions;

  const ExamReport({
    required this.examId,
    required this.examTitle,
    required this.examType,
    required this.faceTrackingEnabled,
    required this.scheduleStatus,
    this.course,
    required this.sessions,
  });

  int    get totalStudents   => sessions.length;
  /// Only students who explicitly finished the exam (status == COMPLETED).
  int    get completedCount  => sessions.where((s) =>
      s.status == SessionStatus.completed).length;
  int    get terminatedCount => sessions.where((s) =>
      s.status == SessionStatus.terminated).length;
  /// Legacy fallback — prefer [ExamReportMetrics.fromStudentEntries].
  double get averageScore    => 0.0;

  factory ExamReport.fromJson(Map<String, dynamic> json) => ExamReport(
        examId:             json['id']                  as int?    ?? 0,
        examTitle:          json['title']               as String? ?? '',
        examType:           json['type']                as String? ?? 'MIDTERM',
        faceTrackingEnabled: json['faceTrackingEnabled'] as bool?  ?? false,
        scheduleStatus:     json['scheduleStatus']      as String? ?? 'SCHEDULED',
        course:             json['course']              as Map<String, dynamic>?,
        sessions: (json['sessions'] as List<dynamic>? ?? [])
            .map((s) => ActiveSession.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class StudentsReport {
  final Map<String, dynamic>    summary;
  final List<StudentReportEntry> students;

  const StudentsReport({required this.summary, required this.students});

  factory StudentsReport.fromJson(Map<String, dynamic> json) => StudentsReport(
        summary:  json['summary']  as Map<String, dynamic>? ?? {},
        students: (json['students'] as List<dynamic>? ?? [])
            .map((s) => StudentReportEntry.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class StudentReportEntry {
  final int            sessionId;
  final int            studentId;
  final String?        nationalId;
  final String?        studentName;
  final SessionStatus  status;
  final double?        score;
  final double?        grade;
  final int            warningCount;
  final String?        cheatingMethod;
  final bool           isSuspicious;
  final DateTime?      startTime;
  final DateTime?      endTime;

  const StudentReportEntry({
    required this.sessionId,
    required this.studentId,
    this.nationalId,
    this.studentName,
    required this.status,
    this.score,
    this.grade,
    required this.warningCount,
    this.cheatingMethod,
    required this.isSuspicious,
    this.startTime,
    this.endTime,
  });

  factory StudentReportEntry.fromJson(Map<String, dynamic> json) {
    final wc = json['warningCount'] as int? ?? 0;
    return StudentReportEntry(
      sessionId:      json['sessionId']    as int? ?? 0,
      studentId:      json['studentId']    as int,
      nationalId:     json['nationalId']   as String?,
      studentName:    json['name']         as String? ?? json['studentName'] as String?,
      status:         SessionStatusX.fromString(json['status'] as String),
      score:          (json['score']  as num?)?.toDouble(),
      grade:          (json['grade']  as num?)?.toDouble(),
      warningCount:   wc,
      cheatingMethod: json['cheatingMethod'] as String?,
      isSuspicious:   wc > 0,
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'] as String)
          : null,
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
    );
  }

  /// True when [other] is a more recent exam session for the same student.
  bool isNewerSessionThan(StudentReportEntry other) {
    if (startTime != null && other.startTime != null) {
      return startTime!.isAfter(other.startTime!);
    }
    return sessionId > other.sessionId;
  }

  StudentReportEntry copyWith({
    int? sessionId,
    int? warningCount,
    bool? isSuspicious,
    double? score,
    SessionStatus? status,
  }) {
    return StudentReportEntry(
      sessionId: sessionId ?? this.sessionId,
      studentId: studentId,
      nationalId: nationalId,
      studentName: studentName,
      status: status ?? this.status,
      score: score ?? this.score,
      grade: grade,
      warningCount: warningCount ?? this.warningCount,
      cheatingMethod: cheatingMethod,
      isSuspicious: isSuspicious ?? this.isSuspicious,
      startTime: startTime,
      endTime: endTime,
    );
  }
}

/// One row per student — latest score/status + highest warning count in the exam.
extension StudentReportEntryListX on List<StudentReportEntry> {
  List<StudentReportEntry> dedupeByLatestSession() {
    final grouped = <int, List<StudentReportEntry>>{};
    for (final s in this) {
      grouped.putIfAbsent(s.studentId, () => []).add(s);
    }

    return grouped.values.map(_mergeStudentSessions).toList()
      ..sort((a, b) {
        final ta = a.startTime ?? DateTime.fromMillisecondsSinceEpoch(0);
        final tb = b.startTime ?? DateTime.fromMillisecondsSinceEpoch(0);
        return tb.compareTo(ta);
      });
  }
}

StudentReportEntry _mergeStudentSessions(List<StudentReportEntry> sessions) {
  StudentReportEntry latest = sessions.first;
  StudentReportEntry? latestCompleted;
  StudentReportEntry maxWarnSession = sessions.first;
  var maxWarn = sessions.first.warningCount;

  for (final s in sessions) {
    if (s.isNewerSessionThan(latest)) latest = s;
    if (s.status == SessionStatus.completed &&
        (latestCompleted == null ||
            s.isNewerSessionThan(latestCompleted))) {
      latestCompleted = s;
    }
    if (s.warningCount > maxWarn ||
        (s.warningCount == maxWarn &&
            s.isNewerSessionThan(maxWarnSession))) {
      maxWarn = s.warningCount;
      maxWarnSession = s;
    }
  }

  final scoreSource = latestCompleted ?? latest;
  var row = latest.copyWith(
    score: scoreSource.score,
    status: scoreSource.status,
  );

  if (maxWarn > row.warningCount) {
    row = row.copyWith(
      sessionId: maxWarnSession.sessionId,
      warningCount: maxWarn,
      isSuspicious: true,
    );
  }

  return row;
}

/// Real dashboard numbers — one row per student (deduped sessions).
class ExamReportMetrics {
  final int totalStudents;
  final int completedCount;
  final int terminatedCount;
  final int suspiciousCount;
  final double averageScore;

  const ExamReportMetrics({
    required this.totalStudents,
    required this.completedCount,
    required this.terminatedCount,
    required this.suspiciousCount,
    required this.averageScore,
  });

  static const empty = ExamReportMetrics(
    totalStudents: 0,
    completedCount: 0,
    terminatedCount: 0,
    suspiciousCount: 0,
    averageScore: 0,
  );

  factory ExamReportMetrics.fromStudentEntries(
    List<StudentReportEntry> raw,
  ) {
    if (raw.isEmpty) return ExamReportMetrics.empty;

    final students = raw.dedupeByLatestSession();
    final completed = students
        .where((s) => s.status == SessionStatus.completed)
        .length;
    final terminated = students
        .where((s) => s.status == SessionStatus.terminated)
        .length;
    final suspicious =
        students.where((s) => s.warningCount > 0 || s.isSuspicious).length;
    final scores = students
        .where((s) => s.score != null)
        .map((s) => s.score!)
        .toList();
    final avg = scores.isEmpty
        ? 0.0
        : scores.reduce((a, b) => a + b) / scores.length;

    return ExamReportMetrics(
      totalStudents: students.length,
      completedCount: completed,
      terminatedCount: terminated,
      suspiciousCount: suspicious,
      averageScore: avg,
    );
  }
}

class ViolationFeedEntry {
  final int                 sessionId;
  final int                 studentId;
  final String?             nationalId;
  final String?             name;
  final int                 warningCount;
  final ViolationFeedDetail? lastViolation;

  const ViolationFeedEntry({
    required this.sessionId,
    required this.studentId,
    this.nationalId,
    this.name,
    required this.warningCount,
    this.lastViolation,
  });

  factory ViolationFeedEntry.fromJson(Map<String, dynamic> json) =>
      ViolationFeedEntry(
        sessionId:    json['sessionId']    as int,
        studentId:    json['studentId']    as int,
        nationalId:   json['nationalId']   as String?,
        name:         json['name']         as String?,
        warningCount: json['warningCount'] as int? ?? 0,
        lastViolation: json['lastViolation'] != null
            ? ViolationFeedDetail.fromJson(
                json['lastViolation'] as Map<String, dynamic>)
            : null,
      );
}

class ViolationFeedDetail {
  final int           id;
  final ViolationType type;
  final DateTime      timestamp;
  final String?       evidenceUrl;
  final int           minutesAgo;

  const ViolationFeedDetail({
    required this.id,
    required this.type,
    required this.timestamp,
    this.evidenceUrl,
    required this.minutesAgo,
  });

  factory ViolationFeedDetail.fromJson(Map<String, dynamic> json) =>
      ViolationFeedDetail(
        id:          json['id']          as int,
        type:        ViolationTypeX.fromString(json['type'] as String),
        timestamp:   DateTime.parse(json['timestamp'] as String),
        evidenceUrl: json['evidenceUrl'] as String?,
        minutesAgo:  json['minutesAgo']  as int? ?? 0,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// UI-ONLY MODELS  (not backed by API)
// ─────────────────────────────────────────────────────────────────────────────

class ExamModel {
  final String   subject;
  final String   professorName;
  final DateTime dateTime;
  final bool     isActive;
  final bool     faceTrackingOn;

  const ExamModel({
    required this.subject,
    required this.professorName,
    required this.dateTime,
    required this.isActive,
    required this.faceTrackingOn,
  });

  String get formattedDate =>
      '${dateTime.day}/${dateTime.month}/${dateTime.year}';

  String get formattedTime {
    final hour        = dateTime.hour;
    final minute      = dateTime.minute.toString().padLeft(2, '0');
    final period      = hour >= 12 ? 'pm' : 'am';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute$period';
  }

  String get examStatus       => isActive ? 'Active' : 'Inactive';
  String get faceTrackingStatus => faceTrackingOn ? 'ON' : 'OFF';
}

class MockExamData {
  MockExamData._();
  static final ExamModel currentExam = ExamModel(
    subject:       'Introduction to Programming',
    professorName: 'Prof.Ethan Carter',
    dateTime:      DateTime(2026, 1, 6, 12, 0),
    isActive:      true,
    faceTrackingOn: false,
  );
}

class StudentModel {
  final String fullName;
  final String nationalId;

  const StudentModel({required this.fullName, required this.nationalId});
  String get firstName => fullName.split(' ').first;
}

class MockStudentData {
  MockStudentData._();
  static const StudentModel currentStudent = StudentModel(
    fullName:   'Lara Grace Bennett',
    nationalId: '30412501400559',
  );
}

class MonitorModel {
  final String  fullName;
  final String  nationalId;
  final String? avatarAssetPath;

  const MonitorModel({
    required this.fullName,
    required this.nationalId,
    this.avatarAssetPath,
  });

  String get firstName => fullName.split(' ').first;
  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }
}

class ScheduledExamModel {
  final String   subject;
  final String   level;
  final DateTime dateTime;
  bool?          accepted;

  ScheduledExamModel({
    required this.subject,
    required this.level,
    required this.dateTime,
    this.accepted,
  });

  String get formattedDate {
    const months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December',
    ];
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }

  String get formattedTime {
    final h      = dateTime.hour;
    final m      = dateTime.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'p.m.' : 'a.m.';
    final dh     = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$dh:$m $period';
  }
}

class MockMonitorData {
  MockMonitorData._();

  static const MonitorModel currentMonitor = MonitorModel(
    fullName:   'Mohammed Hassan',
    nationalId: '19850123700003',
  );

  static List<ScheduledExamModel> scheduledExams = [
    ScheduledExamModel(
      subject:  'Object Oriented Programming',
      level:    'Level 2',
      dateTime: DateTime(2025, 12, 6, 13, 0),
    ),
    ScheduledExamModel(
      subject:  'Data Structures',
      level:    'Level 3',
      dateTime: DateTime(2025, 12, 8, 10, 0),
    ),
    ScheduledExamModel(
      subject:  'Database Systems',
      level:    'Level 4',
      dateTime: DateTime(2025, 12, 10, 14, 30),
    ),
  ];
}

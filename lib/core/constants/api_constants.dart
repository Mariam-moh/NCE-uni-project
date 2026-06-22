// lib/core/constants/api_constants.dart
 
class ApiConstants {
  ApiConstants._();
 
  static const String baseUrl = 'https://nce-backend.aa-labs.tech';
 
  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String login   = '/auth/login';
  /// POST  body: { refreshToken: "..." }
  /// Returns: { success, data: { token, refreshToken? } }
  static const String refresh = '/auth/refresh';
  static const String me      = '/auth/me';
 
  // ── Courses ────────────────────────────────────────────────────────────────
  static const String myCourses  = '/courses/my';
  static const String allCourses = '/courses';
  static String courseExams(int courseId) => '/courses/$courseId/exams';
 
  // ── Exams ──────────────────────────────────────────────────────────────────
  static const String allExams   = '/exam/all';
  static const String startExam  = '/exam/start';
  static const String submitExam = '/exam/submit';
  static String sessionStatus(int sessionId) => '/exam/session/$sessionId';
  /// POST — Content-Type: application/octet-stream (raw camera frame bytes)
  static String analyzeFrame(int sessionId)  => '/exam/analyze/$sessionId';
 
  // ── AI Violations ──────────────────────────────────────────────────────────
  static const String logViolation = '/ai/violation';
 
  // ── Monitor ────────────────────────────────────────────────────────────────
  static const String activeSessions  = '/monitor/active-sessions';
  static const String cheatingMethods = '/monitor/cheating-methods';
  static String monitorSession(int sessionId)       => '/monitor/session/$sessionId';
  static String updateCheatingMethod(int sessionId) => '/monitor/session/$sessionId/cheating-method';
  static String examReport(int examId)              => '/monitor/exam-report/$examId';
  static String studentsReport(int examId)          => '/monitor/exam-report/$examId/students';
  static String violationsFeed(int examId)          => '/monitor/exam-report/$examId/violations';
  static String aggregatedReport(int examId)        => '/monitor/exam-report/$examId/report';
 
  // ── Health ─────────────────────────────────────────────────────────────────
  static const String health = '/health';
 
  // ── Public paths — no Authorization header attached ───────────────────────
  // AuthInterceptor consults this set in onRequest.
  // Add any future public endpoint here instead of modifying the interceptor.
  // /auth/refresh must be public so AuthInterceptor does not attach a
  // stale Bearer token to the refresh call (which would cause a 401 loop).
  static const Set<String> publicPaths = {login, refresh, health};
}
 
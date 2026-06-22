import 'package:flutter/material.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/error/presentation/screens/error_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/exam/presentation/screens/exam_instructions_screen.dart';
import '../../features/exam/presentation/screens/exam_screen.dart';
import '../../features/warnings/presentation/screens/exam_terminated_screen.dart';
import '../../features/results/presentation/screens/results_screen.dart';
import '../../features/monitor/presentation/screens/monitor_dashboard_screen.dart';
import '../../features/monitor/presentation/screens/violation_log_screen.dart';
import '../../features/monitor/presentation/screens/monitor_report_screen.dart';
import '../../features/monitor/presentation/screens/report_total_students_screen.dart';
import '../../features/monitor/presentation/screens/report_normal_students_screen.dart';
import '../../features/monitor/presentation/screens/report_suspicious_students_screen.dart';
import '../../features/monitor/presentation/screens/report_warning_detail_screen.dart';
import '../../features/dean/presentation/screens/dean_dashboard_screen.dart';
import '../../features/dean/presentation/screens/dean_course_detail_screen.dart';
import '../../features/dean/presentation/screens/dean_exam_type_screen.dart';
import '../../features/dean/presentation/screens/dean_exam_report_screen.dart';

class AppRoutes {
  AppRoutes._();

  // ── Shared ─────────────────────────────────────────────────────────────
  static const String splash                    = '/';
  static const String login                     = '/login';
  static const String error                     = '/error';

  // ── Student ────────────────────────────────────────────────────────────
  static const String dashboard                 = '/dashboard';
  static const String examInstructions          = '/exam-instructions';
  static const String exam                      = '/exam';
  static const String examTerminated            = '/exam-terminated';
  static const String results                   = '/results';

  // ── Monitor ────────────────────────────────────────────────────────────
  static const String monitorDashboard          = '/monitor-dashboard';
  static const String monitorViolationLog       = '/monitor-violation-log';
  static const String monitorReport             = '/monitor-report';
  static const String reportTotalStudents       = '/report-total-students';
  static const String reportNormalStudents      = '/report-normal-students';
  static const String reportSuspiciousStudents  = '/report-suspicious-students';
  static const String reportWarningDetail       = '/report-warning-detail';

  // ── Dean ───────────────────────────────────────────────────────────────
  static const String deanDashboard             = '/dean-dashboard';
  static const String deanCourseDetail          = '/dean-course-detail';
  static const String deanExamType              = '/dean-exam-type';
  static const String deanExamReport            = '/dean-exam-report';

  static Map<String, WidgetBuilder> get routes => {
    // Shared
    splash:                   (_) => const SplashScreen(),
    login:                    (_) => const LoginScreen(),
    error:                    (_) => const ErrorScreen(),

    // Student flow
    dashboard:                (_) => const DashboardScreen(),
    examInstructions:         (_) => const ExamInstructionsScreen(),
    exam:                     (_) => const ExamScreen(),
    examTerminated:           (_) => const ExamTerminatedScreen(),
    results:                  (_) => const ResultsScreen(),

    // Monitor flow
    monitorDashboard:         (_) => const MonitorDashboardScreen(),
    monitorViolationLog:      (_) => const ViolationLogScreen(),
    monitorReport:            (_) => const MonitorReportScreen(),
    reportTotalStudents:      (_) => const ReportTotalStudentsScreen(),
    reportNormalStudents:     (_) => const ReportNormalStudentsScreen(),
    reportSuspiciousStudents: (_) => const ReportSuspiciousStudentsScreen(),
    reportWarningDetail:      (_) => const ReportWarningDetailScreen(),

    // Dean flow
    deanDashboard:            (_) => const DeanDashboardScreen(),
    deanCourseDetail:         (_) => const DeanCourseDetailScreen(),
    deanExamType:             (_) => const DeanExamTypeScreen(),
    deanExamReport:           (_) => const DeanExamReportScreen(),
  };
}

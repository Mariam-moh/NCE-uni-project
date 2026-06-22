// lib/features/dean/presentation/screens/dean_exam_report_screen.dart
//
// Wired to DeanBloc → GET /monitor/exam-report/{examId}
// and MonitorBloc → GET /monitor/exam-report/{examId}/students (all / suspicious / normal)
//
// Route args: Map {
//   'course'    : Course           (API Course model)
//   'examType'  : ExamType?
//   'examId'    : int?             (optional — set when navigating from a real exam)
// }
//
// If examId is missing the screen shows a prompt; real usage should pass it.
 
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 
import '../../../../blocs/dean/dean_bloc.dart';
import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/constants/exam_type.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../../../monitor/presentation/widgets/monitor_date_bar.dart';
import '../../../monitor/presentation/widgets/report_stat_card.dart';
 
class DeanExamReportScreen extends StatelessWidget {
  const DeanExamReportScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final course = args?['course'] as Course?;
    final examType = args?['examType'] as ExamType?;
    final examId = args?['examId'] as int?;
 
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = getIt<DeanBloc>();
            if (examId != null) bloc.add(DeanExamReportFetched(examId));
            return bloc;
          },
        ),
        BlocProvider(create: (_) => getIt<MonitorBloc>()),
      ],
      child: _DeanExamReportView(
          course: course, examType: examType, examId: examId),
    );
  }
}
 
class _DeanExamReportView extends StatelessWidget {
  final Course? course;
  final ExamType? examType;
  final int? examId;
 
  const _DeanExamReportView(
      {this.course, this.examType, this.examId});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonitorDateBar(date: DateTime.now()),
            Expanded(
              child: BlocBuilder<DeanBloc, DeanState>(
                builder: (context, state) {
                  if (state is DeanLoading || state is DeanInitial) {
                    return examId == null
                        ? _NoExamIdPrompt(course: course)
                        : const Center(child: CircularProgressIndicator());
                  }
 
                  if (state is DeanError) {
                    return Center(
                        child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(state.message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyText
                              .copyWith(color: Colors.red)),
                    ));
                  }
 
                  if (state is DeanExamReportLoaded) {
                    return _ReportBody(
                      report: state.report,
                      metrics: state.metrics,
                      course: course,
                      examType: examType,
                    );
                  }
 
                  // Initial state with no examId
                  return _NoExamIdPrompt(course: course);
                },
              ),
            ),
            _BottomNavBar(
              onBack: () => Navigator.of(context).pop(),
              onExit: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.deanExamType,
                (route) => route.settings.name == AppRoutes.deanDashboard,
                arguments: course,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
// ── Report body ───────────────────────────────────────────────────────────────
 
class _ReportBody extends StatelessWidget {
  final ExamReport report;
  final ExamReportMetrics metrics;
  final Course? course;
  final ExamType? examType;

  const _ReportBody({
    required this.report,
    required this.metrics,
    this.course,
    this.examType,
  });
 
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header card ─────────────────────────────────────────
          _DeanReportHeader(
              course: course, examType: examType, report: report),
 
          const SizedBox(height: 24),
 
          Text(
            'Student Summary',
            style: AppTextStyles.heading2.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
 
          // ── Stat cards ──────────────────────────────────────────
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ReportStatCard(
                    compact: true,
                    label: 'Total Students',
                    count: metrics.totalStudents,
                    color: AppColors.primaryDark,
                    icon: Icons.people_outline_rounded,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.reportTotalStudents,
                      arguments: {'examId': report.examId},
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ReportStatCard(
                    compact: true,
                    label: 'Completed',
                    count: metrics.completedCount,
                    color: const Color(0xFF1A7A4A),
                    icon: Icons.check_circle_outline_rounded,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.reportNormalStudents,
                      arguments: {'examId': report.examId},
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ReportStatCard(
                    compact: true,
                    label: 'Terminated',
                    count: metrics.terminatedCount,
                    color: Colors.redAccent,
                    icon: Icons.warning_amber_rounded,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.reportSuspiciousStudents,
                      arguments: {'examId': report.examId},
                    ),
                  ),
                ),
              ],
            ),
          ),
 
          const SizedBox(height: 16),

          // ── Live violations (same feed as Monitor) ─────────────────
          _LiveViolationsCard(
            examId: report.examId,
            examTitle: report.examTitle,
          ),

          const SizedBox(height: 16),

          // ── Avg score ───────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.primaryDark.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                const Icon(Icons.bar_chart_rounded,
                    color: AppColors.primaryDark),
                const SizedBox(width: 12),
                Text('Average Score: ',
                    style: AppTextStyles.bodyText.copyWith(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(
                  '${metrics.averageScore.toStringAsFixed(1)}%',
                  style: AppTextStyles.heading2.copyWith(
                      color: AppColors.primaryDark, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 
// ── Live violations entry ─────────────────────────────────────────────────────

class _LiveViolationsCard extends StatelessWidget {
  final int examId;
  final String examTitle;

  const _LiveViolationsCard({
    required this.examId,
    required this.examTitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.monitorViolationLog,
        arguments: {'examId': examId},
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFB71C1C).withValues(alpha: 0.08),
              const Color(0xFFD32F2F).withValues(alpha: 0.04),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFD32F2F).withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFD32F2F).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.visibility_outlined,
                  color: Color(0xFFD32F2F), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live Violations',
                    style: AppTextStyles.bodyText.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: const Color(0xFFB71C1C),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Watch $examTitle in real time',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.subtitleText,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Color(0xFFD32F2F)),
          ],
        ),
      ),
    );
  }
}

// ── Dean Report Header ────────────────────────────────────────────────────────
 
class _DeanReportHeader extends StatelessWidget {
  final Course? course;
  final ExamType? examType;
  final ExamReport report;
 
  const _DeanReportHeader(
      {required this.course, required this.examType, required this.report});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: AppColors.primaryDark.withValues(alpha: 0.22), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course?.name ?? report.examTitle,
            style: AppTextStyles.heading2.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          if (examType != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.primaryDark.withValues(alpha: 0.25)),
              ),
              child: Text(
                examType!.label,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (course != null)
            _InfoRow(
                icon: Icons.book_outlined,
                label: 'Course Code',
                value: course!.code ?? '—'),
          const SizedBox(height: 6),
          _InfoRow(
              icon: Icons.quiz_outlined,
              label: 'Exam',
              value: report.examTitle),
        ],
      ),
    );
  }
}
 
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
 
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
 
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 6),
        Text('$label: ',
            style: AppTextStyles.caption.copyWith(
                fontSize: 12.5,
                color: AppColors.subtitleText,
                fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(value,
              style: AppTextStyles.bodyText.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
 
// ── No exam ID prompt ─────────────────────────────────────────────────────────
 
class _NoExamIdPrompt extends StatelessWidget {
  final Course? course;
  const _NoExamIdPrompt({this.course});
 
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 48, color: AppColors.subtitleText),
            const SizedBox(height: 16),
            Text(
              'No exam selected.\nPlease select an exam from the exam list to view its report.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyText
                  .copyWith(color: AppColors.subtitleText),
            ),
          ],
        ),
      ),
    );
  }
}
 
// ── Bottom nav bar ────────────────────────────────────────────────────────────
 
class _BottomNavBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onExit;
  const _BottomNavBar({required this.onBack, required this.onExit});
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavArrow(icon: Icons.arrow_back_rounded, onTap: onBack),
          Container(
            height: 48,
            width: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                  colors: [Color(0xFF1A5F6A), Color(0xFF2E7D8A)]),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: ElevatedButton(
              onPressed: onExit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('Exit',
                  style: AppTextStyles.buttonLabel.copyWith(fontSize: 16)),
            ),
          ),
          _NavArrow(icon: Icons.arrow_forward_rounded, onTap: onExit),
        ],
      ),
    );
  }
}
 
class _NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavArrow({required this.icon, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.28),
              blurRadius: 9,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
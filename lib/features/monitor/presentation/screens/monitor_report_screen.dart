// lib/features/monitor/presentation/screens/monitor_report_screen.dart
//
// Wired to MonitorBloc — fetches the exam report via
// GET /monitor/exam-report/{examId} + students for real metrics.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../widgets/monitor_date_bar.dart';
import '../widgets/report_scaffold.dart';
import '../widgets/report_stat_card.dart';

class MonitorReportScreen extends StatelessWidget {
  const MonitorReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final examId = _examIdFromArgs(context);
    return BlocProvider(
      create: (_) {
        final bloc = getIt<MonitorBloc>();
        if (examId != null) bloc.add(MonitorExamReportFetched(examId));
        return bloc;
      },
      child: _MonitorReportView(examId: examId),
    );
  }

  int? _examIdFromArgs(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) return args;
    if (args is Map<String, dynamic>) return args['examId'] as int?;
    return null;
  }
}

class _MonitorReportView extends StatefulWidget {
  final int? examId;
  const _MonitorReportView({this.examId});

  @override
  State<_MonitorReportView> createState() => _MonitorReportViewState();
}

class _MonitorReportViewState extends State<_MonitorReportView> {
  Timer? _pollTimer;
  ExamReport? _report;
  ExamReportMetrics? _metrics;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _refresh());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _refresh() {
    final examId = widget.examId;
    if (examId == null || !mounted) return;
    context.read<MonitorBloc>().add(MonitorExamReportFetched(examId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              MonitorDateBar(date: DateTime.now()),
              Expanded(
                child: BlocConsumer<MonitorBloc, MonitorState>(
                  listener: (context, state) {
                    if (state is MonitorExamReportLoaded) {
                      setState(() {
                        _report = state.report;
                        _metrics = state.metrics;
                      });
                    }
                  },
                  builder: (context, state) {
                    if (_report == null &&
                        _metrics == null &&
                        state is MonitorLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (_report == null &&
                        _metrics == null &&
                        state is MonitorError) {
                      return Center(
                        child: Text(state.message,
                            style: AppTextStyles.bodyText
                                .copyWith(color: Colors.red)),
                      );
                    }

                    if (_report != null && _metrics != null) {
                      return _ReportBody(
                        report: _report!,
                        metrics: _metrics!,
                        examId: widget.examId ?? _report!.examId,
                      );
                    }

                    return Center(
                      child: Text(
                        'No exam selected.\nNavigate from the violation log.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyText
                            .copyWith(color: AppColors.subtitleText),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  final ExamReport report;
  final ExamReportMetrics metrics;
  final int examId;

  const _ReportBody({
    required this.report,
    required this.metrics,
    required this.examId,
  });

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: report.examTitle,
      onBack: () => Navigator.of(context).pop(),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primaryDark.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                'Auto-refresh every 5s · unique students',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ),
        ReportStatCard(
          label: 'Total Students',
          count: metrics.totalStudents,
          icon: Icons.people_outline_rounded,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.reportTotalStudents,
            arguments: {'examId': examId},
          ),
        ),
        ReportStatCard(
          label: 'Completed',
          count: metrics.completedCount,
          icon: Icons.check_circle_outline_rounded,
          color: const Color(0xFF2ECC71),
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.reportNormalStudents,
            arguments: {'examId': examId},
          ),
        ),
        ReportStatCard(
          label: 'Terminated',
          count: metrics.terminatedCount,
          icon: Icons.cancel_outlined,
          color: Colors.redAccent,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.reportSuspiciousStudents,
            arguments: {'examId': examId},
          ),
        ),
        ReportStatCard(
          label: 'Avg Score',
          count: 0,
          displayValue: '${metrics.averageScore.toStringAsFixed(1)}%',
          icon: Icons.bar_chart_rounded,
          color: const Color(0xFF3498DB),
        ),
      ],
    );
  }
}

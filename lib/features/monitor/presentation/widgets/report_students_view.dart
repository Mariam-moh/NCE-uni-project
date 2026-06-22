import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/models.dart';
import '../../../../repositories/monitor_repository.dart';
import 'monitor_date_bar.dart';
import 'report_scaffold.dart';
import 'student_table.dart';

/// Shared student list for All / Normal / Suspicious report screens.
/// Polls GET /monitor/exam-report/{examId}/students every 5 seconds.
class ReportStudentsView extends StatefulWidget {
  final String title;
  final StudentReportFilter filter;
  final int examId;

  const ReportStudentsView({
    super.key,
    required this.title,
    required this.filter,
    required this.examId,
  });

  @override
  State<ReportStudentsView> createState() => _ReportStudentsViewState();
}

class _ReportStudentsViewState extends State<ReportStudentsView> {
  Timer? _pollTimer;
  bool _polling = false;
  List<StudentReportEntry> _lastStudents = const [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetch();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _fetch());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _fetch() {
    if (!mounted) return;
    context.read<MonitorBloc>().add(
          MonitorStudentsReportFetched(widget.examId, filter: widget.filter),
        );
  }

  List<StudentReportEntry> _displayStudents(List<StudentReportEntry> raw) {
    if (widget.filter != StudentReportFilter.all) return raw;
    return raw.dedupeByLatestSession();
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
                    if (state is MonitorStudentsReportLoaded &&
                        state.filter == widget.filter) {
                      setState(() {
                        _polling = true;
                        _lastStudents = state.students;
                        _errorMessage = null;
                      });
                    }
                    if (state is MonitorError) {
                      setState(() => _errorMessage = state.message);
                    }
                  },
                  builder: (context, state) {
                    final isFirstLoad =
                        _lastStudents.isEmpty && state is MonitorLoading;

                    if (isFirstLoad) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (_lastStudents.isEmpty && _errorMessage != null) {
                      return Center(
                        child: Text(
                          _errorMessage!,
                          style: AppTextStyles.bodyText
                              .copyWith(color: Colors.red),
                        ),
                      );
                    }

                    if (_lastStudents.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final students = _displayStudents(_lastStudents);
                    return ReportScaffold(
                      title: widget.title,
                      onBack: () => Navigator.of(context).pop(),
                      children: [
                        if (_polling)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDark
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.primaryDark
                                        .withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Text(
                                  'Auto-refresh every 5s',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        StudentTable(
                          students: students,
                          examId: widget.examId,
                        ),
                      ],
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
